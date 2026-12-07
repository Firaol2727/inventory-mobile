import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/offline_store.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/screens/sales_screen.dart';
import 'package:koo/widgets/offline_banner.dart';

String _token({String user = 'user-1', String shop = 'shop-1'}) {
  String part(Object data) =>
      base64Url.encode(utf8.encode(jsonEncode(data))).replaceAll('=', '');
  return '${part({'alg': 'none'})}.${part({'sub': user, 'shopId': shop, 'role': 'OWNER', 'phone': '+447700900123'})}.sig';
}

class _MemoryTokenStore extends TokenStore {
  String? value;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String token) async => value = token;
  @override
  Future<void> delete() async => value = null;
}

/// A pretend server: stock, sales, and a switch to "unplug the internet".
class _FakeApi extends ApiClient {
  _FakeApi() : super(baseUrl: 'http://localhost');

  bool online = true;
  int stock = 10;
  final List<Map<String, dynamic>> savedSales = [];
  final List<Map> salePosts = [];

  /// When set, POST /sales is refused with this message (HTTP 400).
  String? refuseSales;

  void _check() {
    if (!online) {
      onReachable?.call(false);
      throw const ApiException('No internet', network: true);
    }
    onReachable?.call(true);
  }

  @override
  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    _check();
    return switch (path) {
      '/products' => [
        {
          'id': 'p1',
          'name': 'Bread',
          'sku': 'B-1',
          'quantity': stock,
          'sellingPrice': '20.00',
          'costPrice': '12.00',
        },
      ],
      '/sales' => List<dynamic>.from(savedSales.reversed),
      '/reports/dashboard' => <String, dynamic>{},
      '/shops/me/subscription' => {'status': 'active'},
      '/shops/mine' => {
        'shops': [
          {'id': 'shop-1', 'name': 'Piassa store', 'current': true},
        ],
        'maxOwnedShops': 3,
        'ownedCount': 1,
      },
      _ => <dynamic>[],
    };
  }

  @override
  Future<dynamic> post(String path, [Object? body]) async {
    _check();
    if (path == '/auth/login') {
      return {
        'accessToken': _token(),
        'user': {'phone': '+447700900123', 'role': 'OWNER'},
      };
    }
    if (path == '/sales') {
      final sale = Map<String, dynamic>.from(body as Map);
      salePosts.add(sale);
      if (refuseSales != null) {
        throw ApiException(refuseSales!, statusCode: 400);
      }
      for (final existing in savedSales) {
        if (existing['clientRef'] == sale['clientRef']) return existing;
      }
      final quantity =
          ((sale['items'] as List).first as Map)['quantity'] as int;
      stock -= quantity;
      final saved = {
        'id': 'sale-${savedSales.length + 1}',
        'receiptNumber': 'SALE-${savedSales.length + 1}',
        'clientRef': sale['clientRef'],
        'createdAt': sale['soldAt'],
        'status': 'COMPLETED',
        'totalAmount': '${20 * quantity}.00',
        'items': <dynamic>[],
      };
      savedSales.add(saved);
      return saved;
    }
    return <String, dynamic>{};
  }
}

Future<(AppState, _FakeApi, MemoryOfflineStore, _MemoryTokenStore)>
_signedIn() async {
  final api = _FakeApi();
  final store = MemoryOfflineStore();
  final tokens = _MemoryTokenStore();
  final state = AppState(api, tokens, offline: store);
  await state.authenticate(
    identifier: '+447700900123',
    password: 'koo-test-password',
    register: false,
  );
  return (state, api, store, tokens);
}

void main() {
  test('after sign-in the data is saved and opens without internet', () async {
    final (state, api, store, tokens) = await _signedIn();
    expect(state.products.single['name'], 'Bread');
    expect(store.files.keys, contains('cache_user-1'));

    // The app is closed, the internet goes, the app is opened again.
    api.online = false;
    final reopened = AppState(api, tokens, offline: store);
    await reopened.initialize();
    await pumpEventQueue();

    expect(reopened.ready, isTrue);
    expect(reopened.signedIn, isTrue);
    expect(reopened.isOffline, isTrue);
    expect(reopened.error, isNull);
    expect(reopened.products.single['quantity'], 10);
    expect(reopened.currentShop?['name'], 'Piassa store');
    expect(reopened.lastSyncedAt, isNotNull);
  });

  test('a sale made offline is kept, takes stock and syncs once', () async {
    final (state, api, store, _) = await _signedIn();
    api.online = false;

    final sentNow = await state.recordSale(
      items: {'p1': 3},
      discount: 5,
      paymentMethod: 'CASH',
    );

    expect(sentNow, isFalse);
    expect(state.isOffline, isTrue);
    expect(state.waitingSaleCount, 1);
    expect(state.products.single['quantity'], 7);
    final card = state.sales.first as Map;
    expect(card['pending'], isTrue);
    expect(card['totalAmount'], 55.0);
    expect(store.files.keys, contains('queue_user-1'));

    // Back online: the sale goes up with its id and the time it was made.
    api.online = true;
    await state.refresh();

    expect(state.isOffline, isFalse);
    expect(state.waitingSaleCount, 0);
    expect(store.files.containsKey('queue_user-1'), isFalse);
    expect(api.savedSales, hasLength(1));
    final sent = api.salePosts.single;
    expect(sent['clientRef'], matches(RegExp(r'^[0-9a-f-]{36}$')));
    expect(sent['soldAt'], isNotNull);
    expect(sent.containsKey('unitPrice'), isFalse);
    expect(state.products.single['quantity'], 7); // from the server now
    expect((state.sales.first as Map)['receiptNumber'], 'SALE-1');

    // Syncing again sends nothing more.
    await state.refresh();
    expect(api.salePosts, hasLength(1));
  });

  test('a sale the server refuses waits for the user', () async {
    final (state, api, _, _) = await _signedIn();
    api.online = false;
    await state.recordSale(
      items: {'p1': 2},
      discount: 0,
      paymentMethod: 'CASH',
    );

    api
      ..online = true
      ..refuseSales = 'Insufficient stock for Bread; available: 1';
    await state.refresh();

    expect(state.failedSaleCount, 1);
    expect(state.waitingSaleCount, 0);
    expect(
      state.pendingSales.single['error'],
      'Insufficient stock for Bread; available: 1',
    );

    // Not sent again automatically.
    await state.refresh();
    expect(api.salePosts, hasLength(1));

    // After the owner adds stock, "Try again" saves it.
    api.refuseSales = null;
    final problem = await state.retryPendingSale(
      '${state.pendingSales.single['clientRef']}',
    );
    expect(problem, isNull);
    expect(state.pendingSales, isEmpty);
    expect(api.savedSales, hasLength(1));
  });

  test('removing an offline sale puts its items back', () async {
    final (state, api, _, _) = await _signedIn();
    api.online = false;
    await state.recordSale(
      items: {'p1': 4},
      discount: 0,
      paymentMethod: 'CASH',
    );
    expect(state.products.single['quantity'], 6);

    await state.discardPendingSale('${state.pendingSales.single['clientRef']}');

    expect(state.pendingSales, isEmpty);
    expect(state.products.single['quantity'], 10);
    expect(state.sales, isEmpty);
  });

  test(
    'offline sales survive signing out and sync on the next sign-in',
    () async {
      final (state, api, store, _) = await _signedIn();
      api.online = false;
      await state.recordSale(
        items: {'p1': 1},
        discount: 0,
        paymentMethod: 'CASH',
      );

      await state.signOut();
      expect(store.files.containsKey('cache_user-1'), isFalse);
      expect(store.files.containsKey('queue_user-1'), isTrue);
      expect(state.pendingSales, isEmpty);

      api.online = true;
      await state.authenticate(
        identifier: '+447700900123',
        password: 'koo-test-password',
        register: false,
      );
      expect(api.savedSales, hasLength(1));
      expect(state.pendingSales, isEmpty);
    },
  );

  test('a sale lost on a dropped connection is not saved twice', () async {
    final (state, api, _, _) = await _signedIn();
    // The server keeps the sale, but the phone never hears back.
    final clientRef = '6f1d2a3b-4c5d-4e6f-8a9b-0c1d2e3f4a5b';
    api.savedSales.add({'id': 'sale-1', 'clientRef': clientRef});
    final before = api.stock;
    api.online = false;
    await state.recordSale(
      items: {'p1': 1},
      discount: 0,
      paymentMethod: 'CASH',
    );
    state.pendingSales.single['clientRef'] = clientRef;

    api.online = true;
    await state.syncPendingSales();
    expect(api.savedSales, hasLength(1));
    expect(api.stock, before);
  });

  testWidgets('the banner and the sales list show what is waiting', (
    tester,
  ) async {
    late AppState state;
    late _FakeApi api;
    await tester.runAsync(() async {
      final signedIn = await _signedIn();
      state = signedIn.$1;
      api = signedIn.$2;
      api.online = false;
      await state.recordSale(
        items: {'p1': 1},
        discount: 0,
        paymentMethod: 'CASH',
      );
    });

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: KooLocalizations.delegates,
        supportedLocales: KooLocalizations.supportedLocales,
        home: Scaffold(
          body: AnimatedBuilder(
            animation: state,
            builder: (context, _) => Column(
              children: [
                OfflineBanner(state: state),
                Expanded(child: SalesScreen(state: state)),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text("You're offline"), findsOneWidget);
    expect(find.text('1 sale waiting to sync'), findsOneWidget);
    expect(find.text('Saved offline'), findsOneWidget);
    expect(find.text('WAITING TO SYNC'), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);
    expect(find.text('Void'), findsNothing);
  });

  for (final language in ['en', 'am', 'om']) {
    testWidgets('[$language] offline banner and card fit a 320px phone', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      late AppState state;
      await tester.runAsync(() async {
        final signedIn = await _signedIn();
        state = signedIn.$1;
        signedIn.$2.online = false;
        await state.recordSale(
          items: {'p1': 1},
          discount: 0,
          paymentMethod: 'MOBILE_MONEY',
        );
        state.pendingSales.single['error'] =
            'Insufficient stock for Bread; available: 0';
      });
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(language),
          localizationsDelegates: KooLocalizations.delegates,
          supportedLocales: KooLocalizations.supportedLocales,
          home: Scaffold(
            body: Column(
              children: [
                OfflineBanner(state: state),
                Expanded(child: SalesScreen(state: state)),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('offline-banner')), findsOneWidget);
    });
  }
}
