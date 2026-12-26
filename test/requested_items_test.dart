import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/screens/inventory_screen.dart';
import 'package:koo/screens/requested_items_screen.dart';

class _RequestsFakeApi extends ApiClient {
  _RequestsFakeApi() : super(baseUrl: 'http://localhost');

  final List<Map<String, dynamic>> requests = [
    {
      'id': 'req-1',
      'name': 'AA Batteries',
      'notes': 'Pack of 4',
      'requestCount': 2,
      'status': 'PENDING',
      'createdById': 'seller-1',
      'requestedBy': 'Sara',
      'createdAt': DateTime.now().toIso8601String(),
    },
  ];
  final List<String> incremented = [];

  @override
  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    return switch (path) {
      '/requested-items' => List<dynamic>.from(requests),
      '/shops/me/subscription' => {'status': 'active'},
      '/shops/mine' => {'shops': [], 'maxOwnedShops': 3, 'ownedCount': 1},
      _ => <dynamic>[],
    };
  }

  @override
  Future<dynamic> post(String path, [Object? body]) async {
    if (path == '/requested-items') {
      final data = Map<String, dynamic>.from(body as Map);
      final created = {
        'id': 'req-${requests.length + 1}',
        'name': data['name'],
        'notes': data['notes'],
        'requestCount': 1,
        'status': 'PENDING',
        'createdById': 'seller-1',
        'requestedBy': 'Sara',
        'createdAt': DateTime.now().toIso8601String(),
      };
      requests.insert(0, created);
      return created;
    }
    if (path.endsWith('/increment')) {
      incremented.add(path);
      requests.first['requestCount'] =
          (requests.first['requestCount'] as int) + 1;
      return requests.first;
    }
    return <String, dynamic>{};
  }
}

void main() {
  testWidgets('seller and owner can add and increment customer requests; owner sees Add as product', (
    tester,
  ) async {
    Future<void> pumpRequests(String role, _RequestsFakeApi api) async {
      final state = AppState(api, TokenStore())
        ..role = role
        ..requestedItems = List<dynamic>.from(api.requests);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: KooLocalizations.delegates,
          supportedLocales: KooLocalizations.supportedLocales,
          home: RequestedItemsScreen(state: state),
        ),
      );
      await tester.pumpAndSettle();
    }

    final sellerApi = _RequestsFakeApi();
    await pumpRequests('SALES', sellerApi);
    expect(find.text('AA Batteries'), findsOneWidget);
    expect(find.text('Add as product'), findsNothing);

    await tester.tap(find.text('+1 Asked'));
    await tester.pumpAndSettle();
    expect(sellerApi.incremented, ['/requested-items/req-1/increment']);

    await tester.tap(find.text('Add request'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Item name'),
      'Olive Oil 1L',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Olive Oil 1L'), findsOneWidget);

    final ownerApi = _RequestsFakeApi();
    await pumpRequests('OWNER', ownerApi);
    expect(find.text('Add as product'), findsOneWidget);
  });

  testWidgets('inventory search with no matches offers adding to customer requests', (
    tester,
  ) async {
    final state = AppState(_RequestsFakeApi(), TokenStore())
      ..role = 'SALES'
      ..products = [
        {
          'id': 'p-1',
          'name': 'Water',
          'sku': 'WAT-1',
          'quantity': 5,
          'reorderLevel': 1,
          'sellingPrice': 20,
        },
      ];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: KooLocalizations.delegates,
        supportedLocales: KooLocalizations.supportedLocales,
        home: Scaffold(body: InventoryScreen(state: state)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Search name or SKU'),
      'USB Cable',
    );
    await tester.pumpAndSettle();

    expect(find.text('Add "USB Cable" to requested list'), findsOneWidget);
  });
}
