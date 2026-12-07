import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/secure_store.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/screens/auth_screen.dart';
import 'package:koo/widgets/language_picker.dart';

class _NoTokenStore extends TokenStore {
  @override
  Future<String?> read() async => null;
}

AppState _state(MemorySecureStore settings) => AppState(
  ApiClient(baseUrl: 'http://localhost'),
  _NoTokenStore(),
  settings: settings,
);

Widget _app(AppState state, Widget child) => ValueListenableBuilder<Locale?>(
  valueListenable: state.locale,
  builder: (context, locale, _) => MaterialApp(
    locale: locale,
    localizationsDelegates: KooLocalizations.delegates,
    supportedLocales: KooLocalizations.supportedLocales,
    builder: (context, page) {
      KooLocalizations.track(context);
      return page!;
    },
    home: Scaffold(
      appBar: AppBar(title: Builder(builder: (c) => Text(c.l10n.tabStock))),
      body: child,
    ),
  ),
);

void main() {
  test('every language has every string', () {
    final en = lookupAppLocalizations(const Locale('en'));
    for (final code in ['am', 'om']) {
      final strings = lookupAppLocalizations(Locale(code));
      expect(strings.localeName, code);
      expect(strings.save, isNot(en.save), reason: code);
      expect(strings.monthsShort.split(' '), hasLength(12), reason: code);
    }
  });

  testWidgets('pick a language and keep it after a restart', (tester) async {
    final settings = MemorySecureStore();
    final state = _state(settings);
    await tester.pumpWidget(_app(state, LanguageButton(state: state)));
    expect(find.text('Stock'), findsOneWidget);

    await tester.tap(find.byType(LanguageButton));
    await tester.pumpAndSettle();
    expect(find.text('አማርኛ'), findsOneWidget);
    expect(find.text('Afaan Oromoo'), findsOneWidget);
    await tester.tap(find.text('አማርኛ'));
    await tester.pumpAndSettle();

    expect(find.text('ክምችት'), findsOneWidget);
    expect(settings.values['language'], 'am');
    expect(KooLocalizations.current.localeName, 'am');

    final restarted = _state(settings);
    await restarted.initialize();
    expect(restarted.locale.value, const Locale('am'));
  });

  testWidgets('Afaan Oromo works although Flutter has no Oromo Material text', (
    tester,
  ) async {
    final settings = MemorySecureStore()..values['language'] = 'om';
    final state = _state(settings);
    await state.initialize();
    await tester.pumpWidget(_app(state, LanguageButton(state: state)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Kuusaa'), findsOneWidget);
    expect(
      find.text('Afaan Oromoo'),
      findsOneWidget,
    ); // current language on the button
    // Built-in Material labels fall back to English.
    final context = tester.element(find.byType(LanguageButton));
    expect(MaterialLocalizations.of(context).okButtonLabel, 'OK');
  });

  testWidgets('"Same as phone" clears the saved choice', (tester) async {
    final settings = MemorySecureStore()..values['language'] = 'om';
    final state = _state(settings);
    await state.initialize();
    await tester.pumpWidget(_app(state, LanguageButton(state: state)));
    await tester.tap(find.byType(LanguageButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('language-phone')));
    await tester.pumpAndSettle();
    expect(state.locale.value, isNull);
    expect(settings.values.containsKey('language'), isFalse);
    expect(find.text('Stock'), findsOneWidget); // test phone is English
  });

  testWidgets('the sign-in screen has a language button', (tester) async {
    final settings = MemorySecureStore();
    final state = _state(settings);
    await tester.pumpWidget(
      ValueListenableBuilder<Locale?>(
        valueListenable: state.locale,
        builder: (context, locale, _) => MaterialApp(
          locale: locale,
          localizationsDelegates: KooLocalizations.delegates,
          supportedLocales: KooLocalizations.supportedLocales,
          home: AuthScreen(state: state),
        ),
      ),
    );
    expect(find.text('Sign in'), findsOneWidget);
    await tester.tap(find.byType(LanguageButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Afaan Oromoo'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsNothing);
    expect(
      find.text(lookupAppLocalizations(const Locale('om')).authSignInButton),
      findsOneWidget,
    );
    expect(settings.values['language'], 'om');
  });

  test('validators and errors follow the language', () {
    KooLocalizations.use(const Locale('om'));
    addTearDown(() => KooLocalizations.use(const Locale('en')));
    expect(
      KooLocalizations.current.identifierEmpty,
      'Lakkoofsa bilbilaa ykn imeelii keessan galchaa',
    );
  });
}
