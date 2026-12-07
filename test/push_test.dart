import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/push.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/main.dart';

String _token({required String role, String shop = 'shop-1'}) {
  String part(Object data) =>
      base64Url.encode(utf8.encode(jsonEncode(data))).replaceAll('=', '');
  return '${part({'alg': 'none'})}.${part({'sub': 'user-1', 'shopId': shop, 'role': role, 'phone': '+447700900123'})}.sig';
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

/// Records what the app tells the server about this phone.
class _FakeApi extends ApiClient {
  _FakeApi(this.role) : super(baseUrl: 'http://localhost');
  final String role;
  final List<(String, Object?, bool)> posts = [];

  @override
  Future<dynamic> get(String path, {Map<String, String>? query}) async =>
      switch (path) {
        '/reports/dashboard' => <String, dynamic>{},
        '/shops/me/subscription' => {'status': 'active'},
        '/shops/mine' => {
          'shops': [
            {'id': 'shop-1', 'name': 'Piassa', 'current': true},
            {'id': 'shop-2', 'name': 'Bole'},
          ],
          'maxOwnedShops': 3,
          'ownedCount': 2,
        },
        _ => <dynamic>[],
      };

  @override
  Future<dynamic> post(String path, [Object? body]) async {
    // Whether the request was signed in, as the server would see it.
    posts.add((path, body, token != null));
    if (path == '/auth/login') {
      return {
        'accessToken': _token(role: role),
        'user': {'phone': '+447700900123', 'role': role},
      };
    }
    if (path == '/shops/shop-2/switch') {
      return {
        'accessToken': _token(role: role, shop: 'shop-2'),
        'user': {'phone': '+447700900123', 'role': role},
      };
    }
    return <String, dynamic>{};
  }

  List<Object?> bodiesFor(String path) => [
    for (final post in posts)
      if (post.$1 == path) post.$2,
  ];
}

class _FakePush implements PushMessaging {
  String currentToken = 'fcm-1';
  int permissionAsks = 0;
  int deletes = 0;
  final refreshes = StreamController<String>.broadcast();
  final receivedNotes = StreamController<PushNote>.broadcast();
  final openedNotes = StreamController<PushNote>.broadcast();

  @override
  String get platform => 'android';
  @override
  Future<bool> requestPermission() async {
    permissionAsks++;
    return true;
  }

  @override
  Future<String?> token() async => currentToken;
  @override
  Future<void> deleteToken() async => deletes++;
  @override
  Stream<String> get tokenRefreshes => refreshes.stream;
  @override
  Stream<PushNote> get received => receivedNotes.stream;
  @override
  Stream<PushNote> get opened => openedNotes.stream;
  @override
  Future<PushNote?> launchNote() async => null;
}

Future<(AppState, _FakeApi, _FakePush)> _signIn(String role) async {
  final api = _FakeApi(role);
  final push = _FakePush();
  final state = AppState(api, _MemoryTokenStore(), push: push);
  await state.authenticate(
    identifier: '+447700900123',
    password: 'secret-pass',
    register: false,
  );
  await pumpEventQueue();
  return (state, api, push);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'an owner signing in registers this phone and allows notifications',
    () async {
      final (state, api, push) = await _signIn('OWNER');
      expect(push.permissionAsks, 1);
      expect(api.bodiesFor('/devices'), [
        {'token': 'fcm-1', 'platform': 'android', 'language': 'en'},
      ]);

      // Refreshing again doesn't send the same thing twice.
      await state.refresh();
      await pumpEventQueue();
      expect(api.bodiesFor('/devices'), hasLength(1));
    },
  );

  test('sales staff are not asked to allow notifications', () async {
    final (_, api, push) = await _signIn('SALES');
    expect(push.permissionAsks, 0);
    expect(api.bodiesFor('/devices'), hasLength(1));
  });

  test('changing the language or the token updates the server', () async {
    final (state, api, push) = await _signIn('OWNER');
    await state.setLanguage('am');
    await pumpEventQueue();
    expect((api.bodiesFor('/devices').last as Map)['language'], 'am');

    push.currentToken = 'fcm-2';
    push.refreshes.add('fcm-2');
    await pumpEventQueue();
    expect(api.bodiesFor('/devices').last, {
      'token': 'fcm-2',
      'platform': 'android',
      'language': 'am',
    });
  });

  test(
    'signing out stops this phone getting the account\'s notifications',
    () async {
      final (state, api, push) = await _signIn('OWNER');
      await state.signOut();
      final remove = api.posts.lastWhere(
        (post) => post.$1 == '/devices/remove',
      );
      expect(remove.$2, {'token': 'fcm-1'});
      expect(remove.$3, isTrue, reason: 'sent while still signed in');
      expect(push.deletes, 1);
    },
  );

  test(
    'tapping a notification for another shop opens that shop\'s sales',
    () async {
      final (state, api, _) = await _signIn('OWNER');
      state.setTab(4);
      await state.openNotification({'type': 'sale', 'shopId': 'shop-2'});
      expect(
        api.posts.any((post) => post.$1 == '/shops/shop-2/switch'),
        isTrue,
      );
      expect(state.selectedTab, 2);
    },
  );

  testWidgets('a notification arriving while Koo is open shows a banner', (
    tester,
  ) async {
    late AppState state;
    late _FakePush push;
    await tester.runAsync(() async {
      final signedIn = await _signIn('OWNER');
      state = signedIn.$1;
      push = signedIn.$3;
      state.ready = true;
    });
    await tester.pumpWidget(InventoryApp(state: state));
    await tester.pump();
    push.receivedNotes.add(
      const PushNote(
        title: 'New sale · Piassa',
        body: 'Abebe sold 2 × Bread · ETB 40.00',
        data: {'type': 'sale', 'shopId': 'shop-1'},
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('New sale · Piassa'), findsOneWidget);
    expect(find.text('Abebe sold 2 × Bread · ETB 40.00'), findsOneWidget);
    expect(find.text('View'), findsOneWidget);
    await tester.tap(find.text('View'));
    await tester.pump();
    expect(state.selectedTab, 2);
    // Let the banner's timer finish.
    await tester.pump(const Duration(seconds: 7));
  });
}
