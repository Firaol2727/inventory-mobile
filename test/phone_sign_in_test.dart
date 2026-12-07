import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/identity.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/screens/auth_screen.dart';
import 'package:koo/screens/contact_screen.dart';

class _FakeTokenStore extends TokenStore {
  String? saved;
  @override
  Future<void> write(String token) async => saved = token;
}

class _FakeApi extends ApiClient {
  _FakeApi() : super(baseUrl: 'http://localhost');
  final posts = <String, Object?>{};
  final patches = <String, Object?>{};

  @override
  Future<dynamic> post(String path, [Object? body]) async {
    posts[path] = body;
    switch (path) {
      case '/auth/register':
      case '/auth/login':
        return {
          'accessToken': 'token',
          'user': {'email': null, 'phone': '+251911223344', 'role': 'OWNER'},
        };
      case '/auth/password/forgot':
        return {
          'message':
              'If an account uses that phone number or email, '
              'we sent it a 6-digit code.',
        };
    }
    throw ApiException('Unexpected POST $path');
  }

  @override
  Future<dynamic> patch(String path, [Object? body]) async {
    patches[path] = body;
    final data = body as Map;
    return {
      'phone': '+251911223344',
      'email': (data['email'] as String).isEmpty ? null : data['email'],
    };
  }

  @override
  Future<dynamic> get(String path, {Map<String, String>? query}) async =>
      switch (path) {
        '/reports/dashboard' || '/shops/me/subscription' => <String, dynamic>{},
        '/shops/mine' => {'shops': [], 'ownedCount': 1, 'maxOwnedShops': 3},
        _ => <dynamic>[],
      };
}

void main() {
  group('validateIdentifier', () {
    test(
      'accepts Ethiopian phone formats, international numbers and emails',
      () {
        for (final value in [
          '0911223344',
          '0911 22 33 44',
          '911223344',
          '+251 911 223 344',
          '0711223344',
          '+14155552671',
          'owner@example.com',
        ]) {
          expect(validateIdentifier(value), isNull, reason: value);
        }
      },
    );

    test('explains what is wrong', () {
      expect(validateIdentifier(''), 'Enter your phone number or email');
      expect(validateIdentifier('owner@'), 'Enter a valid email address');
      expect(
        validateIdentifier('12345'),
        'Enter a valid phone number, like 0911 223 344',
      );
      expect(validateIdentifier('0811223344'), isNotNull);
    });

    test('accountLabel prefers name, then email, then phone', () {
      expect(accountLabel({'fullName': 'Sara', 'phone': '+2519'}), 'Sara');
      expect(
        accountLabel({'fullName': '', 'phone': '+251911223344'}),
        '+251911223344',
      );
      expect(accountLabel(null, fallback: 'x'), 'x');
    });
  });

  testWidgets('sign up with only a phone number', (tester) async {
    final api = _FakeApi();
    final state = AppState(api, _FakeTokenStore());
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: KooLocalizations.delegates,
        supportedLocales: KooLocalizations.supportedLocales,
        home: AuthScreen(state: state),
      ),
    );
    await tester.tap(find.text('First time here? Create a shop account'));
    await tester.pump();
    expect(find.text('You can add the other one later'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Your name'),
      'Abebe',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone or email'),
      '0911 223 344',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'Long-password-1',
    );
    await tester.ensureVisible(find.text('Create shop account'));
    await tester.tap(find.text('Create shop account'));
    await tester.pumpAndSettle();

    expect((api.posts['/auth/register'] as Map)['identifier'], '0911 223 344');
    expect(state.signedIn, isTrue);
    expect(state.phone, '+251911223344');
    expect(state.email, isNull);
    expect(state.accountLabel, '+251911223344');
  });

  testWidgets('a bad phone number is caught before calling the server', (
    tester,
  ) async {
    final api = _FakeApi();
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
      '12345',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'Long-password-1',
    );
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(
      find.text('Enter a valid phone number, like 0911 223 344'),
      findsOneWidget,
    );
    expect(api.posts, isEmpty);
  });

  testWidgets('forgot password by phone says the code comes to the phone', (
    tester,
  ) async {
    final api = _FakeApi();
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
      '0911223344',
    );
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(api.posts['/auth/password/forgot'], {'identifier': '0911223344'});
    expect(find.text('Check your phone'), findsOneWidget);
    expect(find.text('Change phone'), findsOneWidget);
    await tester.pump(const Duration(seconds: 61));
  });

  testWidgets('add an email to a phone account', (tester) async {
    final api = _FakeApi();
    final state = AppState(api, _FakeTokenStore())..phone = '+251911223344';
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: KooLocalizations.delegates,
        supportedLocales: KooLocalizations.supportedLocales,
        home: ContactScreen(state: state),
      ),
    );

    expect(find.text('+251911223344'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'Owner@Example.com',
    );
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Enter your current password'), findsOneWidget);
    expect(api.patches, isEmpty);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Current password'),
      'my-password-1',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(api.patches['/auth/me/contact'], {
      'phone': '+251911223344',
      'email': 'Owner@Example.com',
      'currentPassword': 'my-password-1',
    });
    expect(state.email, 'Owner@Example.com');
  });

  testWidgets('cannot clear both phone and email', (tester) async {
    final api = _FakeApi();
    final state = AppState(api, _FakeTokenStore())..phone = '+251911223344';
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: KooLocalizations.delegates,
        supportedLocales: KooLocalizations.supportedLocales,
        home: ContactScreen(state: state),
      ),
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone number'),
      '',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Current password'),
      'my-password-1',
    );
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Keep a phone number or an email'), findsOneWidget);
    expect(api.patches, isEmpty);
  });
}
