// The business summary: sales, costs and profit for a month or year, with no
// setup. In Amharic and Afaan Oromo the months are Ethiopian; what is asked of
// the server is always Gregorian.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/ethiopian_calendar.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/screens/summary_screen.dart';

/// 19 December 2026 is 10 Tahsas 2019.
final _today = DateTime(2026, 12, 19);

class _Api extends ApiClient {
  _Api({this.purchases = const []}) : super(baseUrl: 'http://localhost');

  List<Map<String, dynamic>> purchases;
  String netProfit = '5609.00';
  bool fail = false;
  final List<Map<String, String>> salesQueries = [];
  final List<Map<String, String>> purchaseQueries = [];

  @override
  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    if (fail) throw const ApiException('Server is down');
    if (path == '/reports/sales') {
      salesQueries.add(Map.of(query ?? {}));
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
    if (path == '/purchases') {
      purchaseQueries.add(Map.of(query ?? {}));
      return purchases;
    }
    return <dynamic>[];
  }
}

DateTime _local(String iso) => DateTime.parse(iso).toLocal();

void main() {
  tearDown(() => KooLocalizations.use(const Locale('en')));

  late _Api api;
  List<(String, String)> shared = [];

  Future<void> show(
    WidgetTester tester, {
    String lang = 'en',
    double textScale = 1,
    Size size = const Size(400, 1000),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    shared = [];
    final state = AppState(api, TokenStore())..role = 'OWNER';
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
          state: state,
          today: _today,
          onShare: (text, title) async => shared.add((text, title)),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  String text(WidgetTester tester, String key) =>
      tester.widget<Text>(find.byKey(ValueKey(key))).data!;

  setUp(() {
    api = _Api(
      purchases: [
        {'status': 'COMPLETED', 'totalAmount': '3000.00'},
        {'status': 'COMPLETED', 'totalAmount': '1500.00'},
        {'status': 'VOIDED', 'totalAmount': '9999.00'},
      ],
    );
  });

  group('English', () {
    testWidgets('shows sales, costs, profit and stock bought', (tester) async {
      await show(tester);
      expect(text(tester, 'summary-period-label'), 'Dec 2026');
      expect(text(tester, 'summary-sales'), 'ETB 20,710.00');
      expect(find.text('9 sales'), findsOneWidget);
      expect(text(tester, 'summary-cost'), '− ETB 15,001.00');
      expect(text(tester, 'summary-expenses'), '− ETB 100.00');
      expect(text(tester, 'summary-profit'), 'ETB 5,609.00');
      // A voided purchase is left out of the total.
      expect(text(tester, 'summary-stock'), 'ETB 4,500.00');
      expect(
        find.text('An estimate for your own records. It is not a tax return.'),
        findsOneWidget,
      );
    });

    testWidgets('a month asks for the 1st to the 1st, as instants', (
      tester,
    ) async {
      await show(tester);
      final q = api.salesQueries.last;
      expect(_local(q['from']!), DateTime(2026, 12, 1));
      expect(_local(q['to']!), DateTime(2027, 1, 1));
      // Purchases are asked for whole days, both included.
      expect(api.purchaseQueries.last['from'], '2026-12-01');
      expect(api.purchaseQueries.last['to'], '2026-12-31');
    });

    testWidgets('year covers 1 January to 1 January', (tester) async {
      await show(tester);
      await tester.tap(find.text('Year'));
      await tester.pumpAndSettle();
      expect(text(tester, 'summary-period-label'), '2026');
      final q = api.salesQueries.last;
      expect(_local(q['from']!), DateTime(2026));
      expect(_local(q['to']!), DateTime(2027));
      expect(api.purchaseQueries.last['to'], '2026-12-31');
    });

    testWidgets('previous and next move by a month, never into the future', (
      tester,
    ) async {
      await show(tester);
      IconButton next() => tester.widget<IconButton>(
        find.byKey(const ValueKey('summary-next')),
      );
      expect(next().onPressed, isNull);
      await tester.tap(find.byKey(const ValueKey('summary-previous')));
      await tester.pumpAndSettle();
      expect(text(tester, 'summary-period-label'), 'Nov 2026');
      expect(_local(api.salesQueries.last['from']!), DateTime(2026, 11, 1));
      expect(api.purchaseQueries.last['to'], '2026-11-30');
      expect(next().onPressed, isNotNull);
      await tester.tap(find.byKey(const ValueKey('summary-next')));
      await tester.pumpAndSettle();
      expect(text(tester, 'summary-period-label'), 'Dec 2026');
    });

    testWidgets('no purchases total zero', (tester) async {
      api = _Api();
      await show(tester);
      expect(text(tester, 'summary-stock'), 'ETB 0.00');
    });

    testWidgets('a loss shows a minus sign', (tester) async {
      api.netProfit = '-250.00';
      await show(tester);
      expect(text(tester, 'summary-profit'), 'ETB -250.00');
    });

    testWidgets('too many purchases are not totalled', (tester) async {
      api.purchases = [
        for (var i = 0; i < AppState.recordListLimit; i++)
          {'status': 'COMPLETED', 'totalAmount': '1.00'},
      ];
      await show(tester);
      expect(
        find.byKey(const ValueKey('summary-stock-too-many')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('summary-stock')), findsNothing);
      // The share text does not claim a stock total either.
      await tester.tap(find.byKey(const ValueKey('summary-share')));
      await tester.pumpAndSettle();
      expect(shared.single.$1, isNot(contains('Stock you bought')));
    });

    testWidgets('sharing sends a plain-text summary', (tester) async {
      await show(tester);
      await tester.ensureVisible(find.byKey(const ValueKey('summary-share')));
      await tester.tap(find.byKey(const ValueKey('summary-share')));
      await tester.pumpAndSettle();
      final (body, title) = shared.single;
      expect(title, 'Koo summary, Dec 2026');
      expect(
        body,
        [
          'Koo summary, Dec 2026',
          'Sales: ETB 20,710.00 (9 sales)',
          'Cost of what you sold: − ETB 15,001.00',
          'Expenses: − ETB 100.00',
          'Profit: ETB 5,609.00',
          'Stock you bought: ETB 4,500.00',
        ].join('\n'),
      );
    });

    testWidgets('an error offers a retry that reloads', (tester) async {
      api.fail = true;
      await show(tester);
      expect(find.text('Could not load report'), findsOneWidget);
      expect(find.text('Server is down'), findsOneWidget);
      api.fail = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(text(tester, 'summary-profit'), 'ETB 5,609.00');
    });
  });

  group('Amharic', () {
    testWidgets('uses the Ethiopian month and ብር', (tester) async {
      await show(tester, lang: 'am');
      expect(text(tester, 'summary-period-label'), 'ታኅሣሥ 2019');
      expect(text(tester, 'summary-sales'), 'ብር 20,710.00');
      expect(text(tester, 'summary-profit'), 'ብር 5,609.00');
    });

    testWidgets('still asks the server for Gregorian dates', (tester) async {
      await show(tester, lang: 'am');
      final q = api.salesQueries.last;
      // Tahsas 2019 runs 10 December 2026 to 8 January 2027.
      expect(_local(q['from']!), DateTime(2026, 12, 10));
      expect(_local(q['to']!), DateTime(2027, 1, 9));
      expect(q['from'], matches(RegExp(r'^\d{4}-\d{2}-\d{2}T')));
      expect(api.purchaseQueries.last['from'], '2026-12-10');
      expect(api.purchaseQueries.last['to'], '2027-01-08');
    });

    testWidgets('the year runs from 1 Meskerem to Pagume', (tester) async {
      await show(tester, lang: 'am');
      await tester.tap(find.text('ዓመት'));
      await tester.pumpAndSettle();
      expect(text(tester, 'summary-period-label'), '2019');
      final q = api.salesQueries.last;
      // 2019 is a leap year: 1 Meskerem 2019 to 1 Meskerem 2020.
      expect(_local(q['from']!), ethiopianYearStart(_today));
      expect(_local(q['from']!), DateTime(2026, 9, 11));
      expect(_local(q['to']!), DateTime(2027, 9, 12));
    });

    testWidgets('going back lands on Hidar and the right Gregorian days', (
      tester,
    ) async {
      await show(tester, lang: 'am');
      await tester.tap(find.byKey(const ValueKey('summary-previous')));
      await tester.pumpAndSettle();
      expect(text(tester, 'summary-period-label'), 'ኅዳር 2019');
      expect(_local(api.salesQueries.last['from']!), DateTime(2026, 11, 10));
      expect(_local(api.salesQueries.last['to']!), DateTime(2026, 12, 10));
    });
  });

  group('Afaan Oromo', () {
    testWidgets('uses the Ethiopian month and Birr', (tester) async {
      await show(tester, lang: 'om');
      expect(text(tester, 'summary-period-label'), 'Muddee 2019');
      expect(text(tester, 'summary-sales'), 'Birr 20,710.00');
    });
  });

  group('fits a small phone at large text', () {
    for (final lang in ['en', 'am', 'om']) {
      for (final scale in [1.0, 1.5, 2.0]) {
        testWidgets('[$lang] at ${scale}x', (tester) async {
          await show(
            tester,
            lang: lang,
            textScale: scale,
            size: const Size(320, 700),
          );
          expect(tester.takeException(), isNull);
          // The share button is reachable by scrolling, and nothing overflows
          // on the way down.
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('summary-share')),
            200,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  });
}
