import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/screens/auth_screen.dart';

class _FakeTokenStore extends TokenStore {
  String? saved;
  @override
  Future<void> write(String token) async => saved = token;
}

class _FakeApi extends ApiClient {
  _FakeApi() : super(baseUrl: 'http://localhost');
  final posts = <String, Object?>{};
  bool wrongCode = false;

  @override
  Future<dynamic> post(String path, [Object? body]) async {
    posts[path] = body;
    switch (path) {
      case '/auth/password/forgot':
        return {'message': 'If an account uses that email, we sent it a code.'};
      case '/auth/password/reset':
        if (wrongCode) {
          throw const ApiException('That code is wrong or has expired.');
        }
        return {'message': 'Password changed.'};
      case '/auth/login':
        return {
          'accessToken': 'new-token',
          'user': {'email': 'owner@example.com', 'role': 'OWNER'},
        };
    }
    throw ApiException('Unexpected POST $path');
  }

  // Data loaded after signing in.
  @override
  Future<dynamic> get(String path, {Map<String, String>? query}) async =>
      switch (path) {
        '/reports/dashboard' || '/shops/me/subscription' => <String, dynamic>{},
        '/shops/mine' => {'shops': [], 'ownedCount': 1, 'maxOwnedShops': 3},
        _ => <dynamic>[],
      };
}

Future<AppState> _open(WidgetTester tester, _FakeApi api) async {
  final state = AppState(api, _FakeTokenStore());
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: KooLocalizations.delegates,
      supportedLocales: KooLocalizations.supportedLocales,
      home: AuthScreen(state: state),
    ),
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Phone or email'),
    'owner@example.com',
  );
  await tester.tap(find.text('Forgot password?'));
  await tester.pumpAndSettle();
  return state;
}

void main() {
  testWidgets('send a code, set a new password, get signed in', (tester) async {
    final api = _FakeApi();
    final state = await _open(tester, api);

    expect(find.text('Forgot your password?'), findsOneWidget);
    // The email typed on the sign-in screen is carried over.
    expect(find.text('owner@example.com'), findsOneWidget);
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(api.posts['/auth/password/forgot'], {
      'identifier': 'owner@example.com',
    });
    expect(find.text('Check your email'), findsOneWidget);
    expect(find.text('Send a new code in 60s'), findsOneWidget);

    // Validation before calling the server.
    await tester.tap(find.text('Set new password'));
    await tester.pump();
    expect(find.text('Enter the 6 digits we sent you'), findsOneWidget);
    expect(find.text('Use at least 10 characters'), findsOneWidget);
    expect(api.posts.containsKey('/auth/password/reset'), isFalse);

    await tester.enterText(
      find.widgetWithText(TextFormField, '6-digit code'),
      '12a34567',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'New password'),
      'BrandNew-Password1',
    );
    await tester.tap(find.text('Set new password'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(api.posts['/auth/password/reset'], {
      'identifier': 'owner@example.com',
      'code': '123456', // digits only, at most 6
      'password': 'BrandNew-Password1',
    });
    expect(api.posts['/auth/login'], {
      'identifier': 'owner@example.com',
      'password': 'BrandNew-Password1',
    });
    expect(state.signedIn, isTrue);
    expect(find.text('Check your email'), findsNothing);

    await tester.pump(const Duration(seconds: 61)); // let the resend timer end
  });

  testWidgets('a wrong code shows the server message and stays put', (
    tester,
  ) async {
    final api = _FakeApi()..wrongCode = true;
    final state = await _open(tester, api);
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    await tester.enterText(
      find.widgetWithText(TextFormField, '6-digit code'),
      '000000',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'New password'),
      'BrandNew-Password1',
    );
    await tester.tap(find.text('Set new password'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('That code is wrong or has expired.'), findsOneWidget);
    expect(find.text('Check your email'), findsOneWidget);
    expect(api.posts.containsKey('/auth/login'), isFalse);
    expect(state.signedIn, isFalse);

    await tester.pump(const Duration(seconds: 61));
  });

  testWidgets('no link while creating an account', (tester) async {
    final state = AppState(_FakeApi(), _FakeTokenStore());
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: KooLocalizations.delegates,
        supportedLocales: KooLocalizations.supportedLocales,
        home: AuthScreen(state: state),
      ),
    );
    expect(find.text('Forgot password?'), findsOneWidget);
    await tester.tap(find.text('First time here? Create a shop account'));
    await tester.pump();
    expect(find.text('Forgot password?'), findsNothing);
  });
}
