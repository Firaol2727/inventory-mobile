// The optional "tax on sales" line on the business summary: off until an owner
// sets it up, kept per shop on this phone, and only a share of the sales total.
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/secure_store.dart';
import 'package:koo/core/tax_settings.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/screens/summary_screen.dart';

final _today = DateTime(2026, 12, 19);

class _Api extends ApiClient {
  _Api() : super(baseUrl: 'http://localhost');

  String netProfit = '5609.00';

  @override
  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    if (path == '/reports/sales') {
      return {
        'summary': {
          'revenue': '20710.00',
          'transactions': 9,
          'cost': '15001.00',
          'expenses': '100.00',
          'netProfit': netProfit,
        },
        'series': <dynamic>[],
        'rows': <dynamic>[],
      };
    }
    return <dynamic>[];
  }
}

AppState _state(
  MemorySecureStore store, {
  String shop = 'shop-a',
  _Api? api,
}) =>
    AppState(api ?? _Api(), TokenStore(), settings: store)
      ..role = 'OWNER'
      ..shops = [
        {'id': shop, 'name': shop, 'current': true},
      ];

void main() {
  tearDown(() => KooLocalizations.use(const Locale('en')));

  group('TaxSettings', () {
    test('works out tax as a share of sales', () {
      const tax = TaxSettings(enabled: true, rate: 2);
      expect(tax.on(sales: 20710, profit: 5609), closeTo(414.2, 0.0001));
      expect(
        const TaxSettings(enabled: true, rate: 2.5).on(sales: 1000, profit: 1),
        25,
      );
      expect(
        const TaxSettings(enabled: false, rate: 2).on(sales: 20710, profit: 1),
        0,
      );
      expect(TaxSettings.none.on(sales: 100, profit: 100), 0);
    });

    test('works out tax as a share of profit, never below zero', () {
      const tax = TaxSettings(enabled: true, rate: 30, base: TaxBase.profit);
      // 30% of 6,209, whatever the sales were.
      expect(tax.on(sales: 23810, profit: 6209), closeTo(1862.7, 0.0001));
      expect(tax.on(sales: 1, profit: 6209), closeTo(1862.7, 0.0001));
      // A loss, or no profit, has no tax.
      expect(tax.on(sales: 23810, profit: -250), 0);
      expect(tax.on(sales: 23810, profit: 0), 0);
      // Off means off.
      expect(
        const TaxSettings(
          enabled: false,
          rate: 30,
          base: TaxBase.profit,
        ).on(sales: 23810, profit: 6209),
        0,
      );
    });

    test('sales is the default base, and the base counts for equality', () {
      expect(const TaxSettings(enabled: true, rate: 2).base, TaxBase.sales);
      expect(
        const TaxSettings(enabled: true, rate: 2),
        isNot(const TaxSettings(enabled: true, rate: 2, base: TaxBase.profit)),
      );
    });

    test('settings saved before the choice existed count as "of sales"', () {
      final old = TaxSettings.fromJson({'enabled': true, 'rate': 2});
      expect(old, const TaxSettings(enabled: true, rate: 2));
      expect(old.base, TaxBase.sales);
      const profit = TaxSettings(enabled: true, rate: 30, base: TaxBase.profit);
      expect(TaxSettings.fromJson(profit.toJson()), profit);
      // An unknown base falls back to sales.
      expect(
        TaxSettings.fromJson({'enabled': true, 'rate': 2, 'base': '???'}).base,
        TaxBase.sales,
      );
    });

    test('accepts rates above 0 up to 100, with a dot or a comma', () {
      expect(TaxSettings.parseRate('2'), 2);
      expect(TaxSettings.parseRate('2.5'), 2.5);
      expect(TaxSettings.parseRate('2,5'), 2.5);
      expect(TaxSettings.parseRate(' 15 '), 15);
      expect(TaxSettings.parseRate('100'), 100);
      expect(TaxSettings.parseRate('0'), isNull);
      expect(TaxSettings.parseRate('100.01'), isNull);
      expect(TaxSettings.parseRate('-3'), isNull);
      expect(TaxSettings.parseRate(''), isNull);
      expect(TaxSettings.parseRate('abc'), isNull);
    });

    test('formats a rate without needless zeros', () {
      expect(formatRate(2), '2');
      expect(formatRate(2.5), '2.5');
      expect(formatRate(2.25), '2.25');
      expect(formatRate(10), '10');
      expect(formatRate(100), '100');
    });

    test('survives being saved and read back, and ignores bad values', () {
      const tax = TaxSettings(enabled: true, rate: 2.5);
      expect(TaxSettings.fromJson(tax.toJson()), tax);
      // An enabled setting with an unusable rate cannot turn tax on.
      expect(
        TaxSettings.fromJson({'enabled': true, 'rate': 0}),
        TaxSettings.none,
      );
      expect(
        TaxSettings.fromJson({'enabled': true, 'rate': 500}),
        TaxSettings.none,
      );
      expect(TaxSettings.fromJson({}), TaxSettings.none);
    });
  });

  group('stored per shop on the phone', () {
    test('off until set up', () async {
      final state = _state(MemorySecureStore());
      expect(await state.loadTaxSettings(), TaxSettings.none);
    });

    test('kept separately for each shop and across restarts', () async {
      final store = MemorySecureStore();
      final a = _state(store, shop: 'shop-a');
      await a.loadTaxSettings();
      await a.saveTaxSettings(const TaxSettings(enabled: true, rate: 2));
      // The same phone, a different shop.
      final b = _state(store, shop: 'shop-b');
      expect(await b.loadTaxSettings(), TaxSettings.none);
      await b.saveTaxSettings(const TaxSettings(enabled: true, rate: 10));
      // A fresh start of the app reads both back.
      final again = _state(store, shop: 'shop-a');
      expect(
        await again.loadTaxSettings(),
        const TaxSettings(enabled: true, rate: 2),
      );
      final againB = _state(store, shop: 'shop-b');
      expect(
        await againB.loadTaxSettings(),
        const TaxSettings(enabled: true, rate: 10),
      );
      // One entry holds every shop; keys stay lowercase letters and "_".
      expect(store.values.keys.single, 'tax_settings');
      expect(
        (jsonDecode(store.values['tax_settings']!) as Map).keys,
        containsAll(['shop-a', 'shop-b']),
      );
    });

    test('a damaged stored value counts as not set up', () async {
      final store = MemorySecureStore()..values['tax_settings'] = 'not json';
      expect(await _state(store).loadTaxSettings(), TaxSettings.none);
    });
  });

  group('on the summary', () {
    late MemorySecureStore store;
    List<(String, String)> shared = [];

    setUp(() => store = MemorySecureStore());

    Future<AppState> show(
      WidgetTester tester, {
      String lang = 'en',
      double textScale = 1,
      Size size = const Size(400, 1000),
      AppState? state,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      shared = [];
      final app = state ?? _state(store);
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: KooLocalizations.delegates,
          supportedLocales: KooLocalizations.supportedLocales,
          builder: (context, child) {
            KooLocalizations.track(context);
            return MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            );
          },
          home: SummaryScreen(
            // A new screen each time, so a different shop or a restarted app
            // does not reuse the previous screen's state.
            key: UniqueKey(),
            state: app,
            today: _today,
            onShare: (text, title) async => shared.add((text, title)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return app;
    }

    String text(WidgetTester tester, String key) =>
        tester.widget<Text>(find.byKey(ValueKey(key))).data!;

    Future<void> openSheet(WidgetTester tester) async {
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('summary-tax-setup')),
        200,
      );
      // Fully on screen, as a person would scroll it, before tapping.
      await tester.ensureVisible(find.byKey(const ValueKey('summary-tax-setup')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('summary-tax-setup')));
      await tester.pumpAndSettle();
    }

    Future<void> setRate(WidgetTester tester, String rate) async {
      await openSheet(tester);
      final enabled = tester.widget<SwitchListTile>(
        find.byKey(const ValueKey('tax-enabled')),
      );
      if (!enabled.value) {
        await tester.tap(find.byKey(const ValueKey('tax-enabled')));
        await tester.pumpAndSettle();
      }
      await tester.enterText(find.byKey(const ValueKey('tax-rate')), rate);
      await tester.tap(find.byKey(const ValueKey('tax-save')));
      await tester.pumpAndSettle();
    }

    /// Taps the second choice ("profit") in "My tax is a percentage of".
    Future<void> chooseProfit(WidgetTester tester) async {
      final labels = find.descendant(
        of: find.byKey(const ValueKey('tax-base')),
        matching: find.byType(Text),
      );
      await tester.tap(labels.at(1));
      await tester.pumpAndSettle();
    }

    Future<void> setProfitTax(WidgetTester tester, String rate) async {
      await openSheet(tester);
      final on = tester.widget<SwitchListTile>(
        find.byKey(const ValueKey('tax-enabled')),
      );
      if (!on.value) {
        await tester.tap(find.byKey(const ValueKey('tax-enabled')));
        await tester.pumpAndSettle();
      }
      await chooseProfit(tester);
      await tester.enterText(find.byKey(const ValueKey('tax-rate')), rate);
      await tester.tap(find.byKey(const ValueKey('tax-save')));
      await tester.pumpAndSettle();
    }

    testWidgets('shows no tax line until it is set up', (tester) async {
      await show(tester);
      expect(find.byKey(const ValueKey('summary-tax')), findsNothing);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('summary-tax-setup')),
        200,
      );
      expect(find.text('Set up tax'), findsOneWidget);
      // The figures are untouched.
      expect(text(tester, 'summary-profit'), 'ETB 5,609.00');
    });

    testWidgets('setting a rate adds a line worked out from sales', (
      tester,
    ) async {
      await show(tester);
      await setRate(tester, '2');
      expect(find.text('Tax on sales (2%)'), findsOneWidget);
      // 2% of ETB 20,710.00.
      expect(text(tester, 'summary-tax'), 'ETB 414.20');
      // Tax is a separate line: profit is not reduced by it.
      expect(text(tester, 'summary-profit'), 'ETB 5,609.00');
      expect(find.text('Change tax'), findsOneWidget);
    });

    testWidgets('a comma works as the decimal mark', (tester) async {
      await show(tester);
      await setRate(tester, '2,5');
      expect(find.text('Tax on sales (2.5%)'), findsOneWidget);
      expect(text(tester, 'summary-tax'), 'ETB 517.75');
    });

    testWidgets('asks what the tax is a percentage of, sales by default', (
      tester,
    ) async {
      await show(tester);
      await openSheet(tester);
      await tester.tap(find.byKey(const ValueKey('tax-enabled')));
      await tester.pumpAndSettle();
      expect(find.text('My tax is a percentage of'), findsOneWidget);
      final base = tester.widget<SegmentedButton<TaxBase>>(
        find.byKey(const ValueKey('tax-base')),
      );
      expect(base.selected, {TaxBase.sales});
      expect(find.textContaining('share of your sales total'), findsOneWidget);
    });

    testWidgets('a tax on profit is worked out from profit, not sales', (
      tester,
    ) async {
      await show(tester);
      await setProfitTax(tester, '30');
      expect(find.text('Tax on profit (30%)'), findsOneWidget);
      expect(find.text('Tax on sales (30%)'), findsNothing);
      // 30% of the profit, ETB 5,609.00, not of the sales.
      expect(text(tester, 'summary-tax'), 'ETB 1,682.70');
      expect(text(tester, 'summary-profit'), 'ETB 5,609.00');
    });

    testWidgets('the help changes with the choice', (tester) async {
      await show(tester);
      await openSheet(tester);
      await tester.tap(find.byKey(const ValueKey('tax-enabled')));
      await tester.pumpAndSettle();
      await chooseProfit(tester);
      expect(find.textContaining('a loss counts as zero'), findsOneWidget);
      expect(find.textContaining('whole year'), findsOneWidget);
      expect(find.textContaining('share of your sales total'), findsNothing);
    });

    testWidgets('a loss means no tax on profit', (tester) async {
      final api = _Api()..netProfit = '-250.00';
      await show(tester, state: _state(store, api: api));
      await setProfitTax(tester, '30');
      expect(find.text('Tax on profit (30%)'), findsOneWidget);
      expect(text(tester, 'summary-tax'), 'ETB 0.00');
      expect(text(tester, 'summary-profit'), 'ETB -250.00');
    });

    testWidgets('the choice is remembered and can be changed back', (
      tester,
    ) async {
      await show(tester);
      await setProfitTax(tester, '30');
      // A restarted app, same phone: still "of profit".
      await show(tester, state: _state(store));
      expect(find.text('Tax on profit (30%)'), findsOneWidget);
      await openSheet(tester);
      expect(
        tester
            .widget<SegmentedButton<TaxBase>>(
              find.byKey(const ValueKey('tax-base')),
            )
            .selected,
        {TaxBase.profit},
      );
      // Change it back to sales; the same 30% now applies to sales.
      await tester.tap(
        find
            .descendant(
              of: find.byKey(const ValueKey('tax-base')),
              matching: find.byType(Text),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('tax-save')));
      await tester.pumpAndSettle();
      expect(find.text('Tax on sales (30%)'), findsOneWidget);
      expect(text(tester, 'summary-tax'), 'ETB 6,213.00');
    });

    testWidgets('a setting saved before the choice existed is "of sales"', (
      tester,
    ) async {
      store.values['tax_settings'] =
          '{"shop-a":{"enabled":true,"rate":2.0}}';
      await show(tester);
      expect(find.text('Tax on sales (2%)'), findsOneWidget);
      expect(text(tester, 'summary-tax'), 'ETB 414.20');
    });

    testWidgets('the shared text carries the profit tax line', (tester) async {
      await show(tester);
      await setProfitTax(tester, '30');
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('summary-share')),
        200,
      );
      await tester.tap(find.byKey(const ValueKey('summary-share')));
      await tester.pumpAndSettle();
      expect(
        shared.single.$1.split('\n'),
        contains('Tax on profit (30%): ETB 1,682.70'),
      );
    });

    testWidgets('Amharic and Afaan Oromo name the profit tax too', (
      tester,
    ) async {
      await show(tester, lang: 'am');
      await setProfitTax(tester, '30');
      expect(find.text('በትርፍ ላይ ታክስ (30%)'), findsOneWidget);
      expect(text(tester, 'summary-tax'), 'ብር 1,682.70');
      await show(tester, lang: 'om', state: _state(store));
      expect(find.text("Taaksii bu'aa irratti (30%)"), findsOneWidget);
      expect(text(tester, 'summary-tax'), 'Birr 1,682.70');
    });

    testWidgets('is remembered after leaving and coming back', (tester) async {
      await show(tester);
      await setRate(tester, '2');
      // A new screen on a restarted app, same phone storage.
      await show(tester, state: _state(store));
      expect(find.text('Tax on sales (2%)'), findsOneWidget);
      expect(text(tester, 'summary-tax'), 'ETB 414.20');
    });

    testWidgets('another shop on the same phone has its own setting', (
      tester,
    ) async {
      await show(tester);
      await setRate(tester, '2');
      await show(tester, state: _state(store, shop: 'shop-b'));
      expect(find.byKey(const ValueKey('summary-tax')), findsNothing);
    });

    testWidgets('a rate that is empty, zero or too big is refused', (
      tester,
    ) async {
      final state = await show(tester);
      for (final bad in ['', '0', '150']) {
        await openSheet(tester);
        final on = tester.widget<SwitchListTile>(
          find.byKey(const ValueKey('tax-enabled')),
        );
        if (!on.value) {
          await tester.tap(find.byKey(const ValueKey('tax-enabled')));
          await tester.pumpAndSettle();
        }
        await tester.enterText(find.byKey(const ValueKey('tax-rate')), bad);
        await tester.tap(find.byKey(const ValueKey('tax-save')));
        await tester.pumpAndSettle();
        expect(
          find.text('Enter a rate above 0 and up to 100.'),
          findsOneWidget,
          reason: 'rate "$bad"',
        );
        // The sheet stays open and nothing is saved.
        expect(find.byKey(const ValueKey('tax-save')), findsOneWidget);
        expect(await state.loadTaxSettings(), TaxSettings.none);
        // Close it for the next try.
        await tester.tapAt(const Offset(200, 40));
        await tester.pumpAndSettle();
      }
      expect(find.byKey(const ValueKey('summary-tax')), findsNothing);
    });

    testWidgets('the field does not take a minus sign or letters', (
      tester,
    ) async {
      await show(tester);
      await openSheet(tester);
      await tester.tap(find.byKey(const ValueKey('tax-enabled')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('tax-rate')), '-5');
      expect(
        tester.widget<TextField>(find.byKey(const ValueKey('tax-rate'))).controller!.text,
        '5',
      );
      await tester.enterText(find.byKey(const ValueKey('tax-rate')), '1a2');
      expect(
        tester.widget<TextField>(find.byKey(const ValueKey('tax-rate'))).controller!.text,
        '12',
      );
    });

    testWidgets('switching it off removes the line but remembers the rate', (
      tester,
    ) async {
      final state = await show(tester);
      await setRate(tester, '2');
      await openSheet(tester);
      await tester.tap(find.byKey(const ValueKey('tax-enabled')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('tax-save')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('summary-tax')), findsNothing);
      expect(find.text('Set up tax'), findsOneWidget);
      expect(
        await state.loadTaxSettings(),
        const TaxSettings(enabled: false, rate: 2),
      );
      // Turning it on again shows the rate that was there.
      await openSheet(tester);
      await tester.tap(find.byKey(const ValueKey('tax-enabled')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byKey(const ValueKey('tax-rate'))).controller!
            .text,
        '2',
      );
    });

    testWidgets('the shared text includes the tax line', (tester) async {
      await show(tester);
      await setRate(tester, '2');
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('summary-share')),
        200,
      );
      await tester.tap(find.byKey(const ValueKey('summary-share')));
      await tester.pumpAndSettle();
      final lines = shared.single.$1.split('\n');
      expect(lines, contains('Tax on sales (2%): ETB 414.20'));
      // It sits right after the profit line.
      expect(
        lines.indexOf('Tax on sales (2%): ETB 414.20'),
        lines.indexOf('Profit: ETB 5,609.00') + 1,
      );
    });

    testWidgets('Amharic and Afaan Oromo use their own words and currency', (
      tester,
    ) async {
      await show(tester, lang: 'am');
      await setRate(tester, '2');
      expect(find.text('በሽያጭ ላይ ታክስ (2%)'), findsOneWidget);
      expect(text(tester, 'summary-tax'), 'ብር 414.20');
      await show(tester, lang: 'om', state: _state(store));
      expect(find.text('Taaksii gurgurtaa irratti (2%)'), findsOneWidget);
      expect(text(tester, 'summary-tax'), 'Birr 414.20');
    });

    for (final lang in ['en', 'am', 'om']) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('[$lang] the setup sheet fits 320px at ${scale}x', (
          tester,
        ) async {
          await show(
            tester,
            lang: lang,
            textScale: scale,
            size: const Size(320, 700),
          );
          await openSheet(tester);
          await tester.tap(find.byKey(const ValueKey('tax-enabled')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          Future<void> save() async {
            // The sheet scrolls; a person scrolls to Save on a small phone.
            await tester.ensureVisible(find.byKey(const ValueKey('tax-save')));
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const ValueKey('tax-save')));
            await tester.pumpAndSettle();
          }

          await tester.enterText(find.byKey(const ValueKey('tax-rate')), '0');
          await save();
          // The error message is shown without overflowing.
          expect(find.byKey(const ValueKey('tax-save')), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tester.enterText(find.byKey(const ValueKey('tax-rate')), '15');
          await save();
          expect(find.byKey(const ValueKey('tax-save')), findsNothing);
          expect(tester.takeException(), isNull);
          // And so does the summary with its new tax line.
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('summary-tax')),
            -100,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
