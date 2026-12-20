// Amharic and Afaan Oromo show Ethiopian dates and "ብር" / "Birr"; English is
// unchanged. Whatever the language, dates sent to the server are Gregorian.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/ethiopian_calendar.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/screens/records_screen.dart';
import 'package:koo/screens/reports_screen.dart';
import 'package:koo/widgets/app_date_picker.dart';
import 'package:koo/widgets/common.dart';

/// 19 December 2026 is 10 Tahsas 2019 (Tahsas runs 10 Dec to 8 Jan).
final _day = DateTime(2026, 12, 19);

void _use(String lang) => KooLocalizations.use(Locale(lang));

void main() {
  tearDown(() => KooLocalizations.use(const Locale('en')));

  group('currency name', () {
    test('birr is ብር in Amharic, Birr in Afaan Oromo, ETB in English', () {
      _use('en');
      expect(money(1500), 'ETB 1,500.00');
      _use('am');
      expect(money(1500), 'ብር 1,500.00');
      expect(money(-5), 'ብር -5.00');
      _use('om');
      expect(money(1500), 'Birr 1,500.00');
    });

    test('another currency keeps its code in every language', () {
      for (final lang in ['en', 'am', 'om']) {
        _use(lang);
        expect(currencyLabel('USD'), 'USD');
      }
    });
  });

  group('date labels', () {
    test('English stays Gregorian', () {
      _use('en');
      expect(showsEthiopianDates, isFalse);
      expect(formatDay(_day), '19 Dec 2026');
      expect(formatDay(_day, year: false), '19 Dec');
    });

    test('Amharic and Afaan Oromo use the Ethiopian calendar', () {
      _use('am');
      expect(showsEthiopianDates, isTrue);
      expect(formatDay(_day), '10 ታኅሣሥ 2019');
      expect(formatDay(_day, year: false), '10 ታኅሣሥ');
      _use('om');
      expect(formatDay(_day), '10 Muddee 2019');
    });

    test('a timestamp from the server is shown in the Ethiopian calendar', () {
      _use('am');
      // The server sends Gregorian timestamps; only the display changes.
      final stamp = DateTime(2026, 12, 19, 14, 5).toUtc().toIso8601String();
      expect(dateLabel(stamp), '10 ታኅሣሥ · 14:05');
      _use('en');
      expect(dateLabel(stamp), '19 Dec · 14:05');
    });
  });

  group('month ranges', () {
    test('English: calendar months', () {
      _use('en');
      final thisMonth = recordsRange(RecordsPeriod.thisMonth, _day);
      expect(thisMonth.start, DateTime(2026, 12, 1));
      expect(thisMonth.end, _day);
      final last = recordsRange(RecordsPeriod.lastMonth, _day);
      expect(last.start, DateTime(2026, 11, 1));
      expect(last.end, DateTime(2026, 11, 30));
    });

    test('Amharic: Ethiopian months, still Gregorian dates', () {
      _use('am');
      final thisMonth = recordsRange(RecordsPeriod.thisMonth, _day);
      expect(thisMonth.start, DateTime(2026, 12, 10));
      expect(thisMonth.end, _day);
      final last = recordsRange(RecordsPeriod.lastMonth, _day);
      expect(last.start, DateTime(2026, 11, 10));
      expect(last.end, DateTime(2026, 12, 9));
    });
  });

  group('date picker', () {
    DateTime? picked;
    DateTimeRange? pickedRange;

    Future<void> open(
      WidgetTester tester,
      String lang,
      Future<void> Function(BuildContext) onTap,
    ) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      picked = null;
      pickedRange = null;
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: KooLocalizations.delegates,
          supportedLocales: KooLocalizations.supportedLocales,
          builder: (context, child) {
            KooLocalizations.track(context);
            return child!;
          },
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => onTap(context),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    testWidgets('English uses the standard picker', (tester) async {
      await open(tester, 'en', (context) async {
        picked = await pickDate(
          context,
          initial: _day,
          first: DateTime(2021),
          last: _day,
        );
      });
      expect(find.byType(EthiopianDatePickerDialog), findsNothing);
      expect(find.byType(DatePickerDialog), findsOneWidget);
    });

    testWidgets('Amharic: tapping a day returns a Gregorian date', (
      tester,
    ) async {
      await open(tester, 'am', (context) async {
        picked = await pickDate(
          context,
          initial: _day,
          first: DateTime(2021),
          last: DateTime(2026, 12, 31),
        );
      });
      expect(find.byType(EthiopianDatePickerDialog), findsOneWidget);
      // Opens on the month of the starting day, and shows it in Ethiopian.
      expect(find.text('10 ታኅሣሥ 2019'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('ethiopian-day-5')));
      await tester.pumpAndSettle();
      expect(find.text('5 ታኅሣሥ 2019'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('ethiopian-picker-ok')));
      await tester.pumpAndSettle();
      // 5 Tahsas 2019 is 14 December 2026.
      expect(picked, DateTime(2026, 12, 14));
      expect(picked!.isUtc, isFalse);
    });

    testWidgets('days after the last allowed day cannot be picked', (
      tester,
    ) async {
      await open(tester, 'am', (context) async {
        picked = await pickDate(
          context,
          initial: _day,
          first: DateTime(2021),
          last: _day,
        );
      });
      // Tahsas 15 is 24 December, after the last allowed day.
      await tester.tap(find.byKey(const ValueKey('ethiopian-day-15')));
      await tester.pumpAndSettle();
      expect(find.text('10 ታኅሣሥ 2019'), findsOneWidget);
      // The next-month button is off because this is the last month.
      final next = tester.widget<IconButton>(
        find.byKey(const ValueKey('ethiopian-picker-next')),
      );
      expect(next.onPressed, isNull);
      await tester.tap(find.byKey(const ValueKey('ethiopian-picker-ok')));
      await tester.pumpAndSettle();
      expect(picked, DateTime(2026, 12, 19));
    });

    testWidgets('going back a month lands on the right Gregorian day', (
      tester,
    ) async {
      await open(tester, 'om', (context) async {
        picked = await pickDate(
          context,
          initial: _day,
          first: DateTime(2021),
          last: _day,
        );
      });
      await tester.tap(find.byKey(const ValueKey('ethiopian-picker-previous')));
      await tester.pumpAndSettle();
      // Hidar 2019 runs 10 November to 9 December; its 30th is 9 December.
      await tester.tap(find.byKey(const ValueKey('ethiopian-day-30')));
      await tester.pumpAndSettle();
      expect(find.text('30 Sadaasa 2019'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('ethiopian-picker-ok')));
      await tester.pumpAndSettle();
      expect(picked, DateTime(2026, 12, 9));
    });

    testWidgets('a range is two taps and comes back Gregorian', (tester) async {
      await open(tester, 'am', (context) async {
        pickedRange = await pickDateRange(
          context,
          initial: DateTimeRange(start: DateTime(2026, 12, 12), end: _day),
          first: DateTime(2021),
          last: DateTime(2026, 12, 31),
        );
      });
      await tester.tap(find.byKey(const ValueKey('ethiopian-day-3')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ethiopian-day-20')));
      await tester.pumpAndSettle();
      expect(find.text('3 ታኅሣሥ 2019 – 20 ታኅሣሥ 2019'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('ethiopian-picker-ok')));
      await tester.pumpAndSettle();
      expect(pickedRange?.start, DateTime(2026, 12, 12));
      expect(pickedRange?.end, DateTime(2026, 12, 29));
    });

    testWidgets('cancel returns nothing', (tester) async {
      await open(tester, 'am', (context) async {
        picked = await pickDate(
          context,
          initial: _day,
          first: DateTime(2021),
          last: _day,
        );
      });
      await tester.tap(find.byType(TextButton).first);
      await tester.pumpAndSettle();
      expect(picked, isNull);
      expect(find.byType(EthiopianDatePickerDialog), findsNothing);
    });
  });

  group('reports send Gregorian dates', () {
    Future<_Api> show(WidgetTester tester, String lang) async {
      tester.view.physicalSize = const Size(400, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final api = _Api();
      final state = AppState(api, TokenStore())..role = 'OWNER';
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(lang),
          localizationsDelegates: KooLocalizations.delegates,
          supportedLocales: KooLocalizations.supportedLocales,
          builder: (context, child) {
            KooLocalizations.track(context);
            return child!;
          },
          home: Scaffold(body: ReportsScreen(state: state)),
        ),
      );
      await tester.pumpAndSettle();
      return api;
    }

    DateTime local(String iso) => DateTime.parse(iso).toLocal();

    testWidgets('English month: the 1st to the 1st of next month', (
      tester,
    ) async {
      final api = await show(tester, 'en');
      final now = DateTime.now();
      expect(local(api.last['from']!), DateTime(now.year, now.month));
      expect(local(api.last['to']!), DateTime(now.year, now.month + 1));
      expect(api.last['bucket'], 'day');
    });

    testWidgets('Amharic month: an Ethiopian month, as Gregorian dates', (
      tester,
    ) async {
      final api = await show(tester, 'am');
      final now = DateTime.now();
      final from = local(api.last['from']!);
      final to = local(api.last['to']!);
      expect(from, ethiopianMonthStart(now));
      expect(to, ethiopianNextMonthStart(now));
      // Ethiopian months never start on the 1st, so this is not the Gregorian
      // month, and the values are ordinary ISO timestamps.
      expect(from.day, isNot(1));
      expect(api.last['from'], matches(RegExp(r'^\d{4}-\d{2}-\d{2}T')));
      // The heading shows the Ethiopian month and year.
      final e = EthiopianDate.fromGregorian(now);
      final name = ethiopianMonthNames['am']![e.month - 1];
      expect(find.text('$name ${e.year}'), findsWidgets);
    });

    testWidgets('Amharic year: 1 Meskerem, with daily totals', (tester) async {
      final api = await show(tester, 'am');
      await tester.tap(find.text(KooLocalizations.current.reportsYear).first);
      await tester.pumpAndSettle();
      final now = DateTime.now();
      expect(local(api.last['from']!), ethiopianYearStart(now));
      // Ethiopian months are added up from days, not the server's months.
      expect(api.last['bucket'], 'day');
    });

    testWidgets('English year keeps the server monthly totals', (
      tester,
    ) async {
      final api = await show(tester, 'en');
      await tester.tap(find.text(KooLocalizations.current.reportsYear).first);
      await tester.pumpAndSettle();
      expect(local(api.last['from']!), DateTime(DateTime.now().year));
      expect(api.last['bucket'], 'month');
    });
  });
}

class _Api extends ApiClient {
  _Api() : super(baseUrl: 'http://localhost');
  final List<Map<String, String>> queries = [];
  Map<String, String> get last => queries.last;

  @override
  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    if (path == '/reports/sales') queries.add(Map.of(query ?? {}));
    return {
      'summary': {'revenue': '0', 'netProfit': '0'},
      'series': <dynamic>[],
      'rows': <dynamic>[],
    };
  }
}
