import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/secure_store.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/main.dart';
import 'package:koo/screens/auth_screen.dart';
import 'package:koo/screens/welcome_screen.dart';
import 'package:koo/widgets/koo_logo.dart';

class _NoTokenStore extends TokenStore {
  @override
  Future<String?> read() async => null;
}

Future<AppState> _open(WidgetTester tester, MemorySecureStore settings) async {
  final state = AppState(
    ApiClient(baseUrl: 'http://localhost'),
    _NoTokenStore(),
    settings: settings,
  );
  await tester.pumpWidget(InventoryApp(state: state));
  await state.initialize();
  await tester.pumpAndSettle();
  return state;
}

void _phone(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('first open: tour, then sign-in; not shown again', (
    tester,
  ) async {
    _phone(tester, const Size(390, 844));
    final settings = MemorySecureStore();
    await _open(tester, settings);

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('Welcome to Koo'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.byKey(const ValueKey('welcome-next')));
      await tester.pumpAndSettle();
    }
    expect(find.text('Your team, safely'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.byType(KooLogo), findsOneWidget);
    expect(settings.values['intro_seen'], 'yes');

    await tester.pumpWidget(const SizedBox());
    await _open(tester, settings);
    expect(find.byType(WelcomeScreen), findsNothing);
    expect(find.byType(AuthScreen), findsOneWidget);
  });

  testWidgets('Skip goes straight to sign-in', (tester) async {
    _phone(tester, const Size(390, 844));
    final settings = MemorySecureStore();
    await _open(tester, settings);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.byType(AuthScreen), findsOneWidget);
    expect(settings.values['intro_seen'], 'yes');
  });

  testWidgets('swiping moves through the pages', (tester) async {
    _phone(tester, const Size(390, 844));
    await _open(tester, MemorySecureStore());
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('Always know your stock'), findsOneWidget);
  });

  testWidgets('the tour can be read in Amharic from the first page', (
    tester,
  ) async {
    _phone(tester, const Size(390, 844));
    final settings = MemorySecureStore()..values['language'] = 'am';
    await _open(tester, settings);
    expect(
      find.text(lookupAppLocalizations(const Locale('am')).welcomeIntroTitle),
      findsOneWidget,
    );
  });

  for (final code in ['en', 'am', 'om']) {
    for (final size in const [Size(360, 780), Size(320, 568)]) {
      testWidgets(
        '[$code] every page fits on a ${size.width.toInt()}px phone',
        (tester) async {
          _phone(tester, size);
          final settings = MemorySecureStore()..values['language'] = code;
          await _open(tester, settings);
          for (var i = 0; i < 5; i++) {
            expect(tester.takeException(), isNull, reason: 'page ${i + 1}');
            if (i < 4) {
              await tester.tap(find.byKey(const ValueKey('welcome-next')));
              await tester.pumpAndSettle();
            }
          }
        },
      );
    }
  }
}
