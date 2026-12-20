import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/screens/reports_screen.dart';

/// Answers the sales report with one day of sales: the 3rd of this month.
class _ReportApi extends ApiClient {
  _ReportApi() : super(baseUrl: 'http://localhost');

  @override
  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    final now = DateTime.now();
    // The calendar day in the phone's time zone, as the server sends it.
    final day = '${now.year}-${'${now.month}'.padLeft(2, '0')}-03';
    return {
      'summary': {'revenue': '12480.00', 'netProfit': '3920.00'},
      'series': [
        {'date': day, 'revenue': '12480.00', 'netProfit': '3920.00'},
      ],
      'rows': <dynamic>[],
    };
  }
}

Future<void> _pump(
  WidgetTester tester, {
  required String role,
  String lang = 'en',
}) async {
  tester.view.physicalSize = const Size(400, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final state = AppState(_ReportApi(), TokenStore())..role = role;
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(lang),
      localizationsDelegates: KooLocalizations.delegates,
      supportedLocales: KooLocalizations.supportedLocales,
      home: Scaffold(body: ReportsScreen(state: state)),
    ),
  );
  await tester.pumpAndSettle();
}

/// Taps the bar of the [index]th day (0-based) in the scrolling chart.
Future<void> _tapDay(WidgetTester tester, int index) async {
  final chart = find.byKey(const ValueKey('report-chart'));
  final now = DateTime.now();
  final days = DateTime(now.year, now.month + 1, 0).day;
  final width = tester.getSize(chart).width;
  final step = (width - 4) / days;
  final x = 2 + step * (index + .5);
  await tester.ensureVisible(chart);
  // Scroll the bar into view first (a zero-length drag would be a tap).
  final scroll = (x - 150).clamp(0, double.infinity).toDouble();
  if (scroll > 0) {
    await tester.drag(
      find
          .ancestor(of: chart, matching: find.byType(SingleChildScrollView))
          .first,
      Offset(-scroll, 0),
    );
  }
  await tester.pumpAndSettle();
  final topLeft = tester.getTopLeft(chart);
  await tester.tapAt(topLeft + Offset(x, 120));
  await tester.pumpAndSettle();
}

/// Text inside the panel that shows the tapped bar (3rd of the month).
Finder _inPanel(String text) => find.descendant(
  of: find.byKey(const ValueKey('detail-2')),
  matching: find.textContaining(text, findRichText: true),
);

void main() {
  testWidgets('tapping a bar shows its sales and profit', (tester) async {
    await _pump(tester, role: 'OWNER');
    expect(find.text('Tap a bar to see its numbers'), findsOneWidget);

    await _tapDay(tester, 2);

    expect(find.text('Tap a bar to see its numbers'), findsNothing);
    expect(_inPanel('Total sales ETB 12,480.00'), findsOneWidget);
    expect(_inPanel('Net profit ETB 3,920.00'), findsOneWidget);

    // Tapping the same bar again hides the numbers.
    await _tapDay(tester, 2);
    expect(find.text('Tap a bar to see its numbers'), findsOneWidget);
  });

  testWidgets('sales staff see their sales but no profit', (tester) async {
    await _pump(tester, role: 'SALES');
    await _tapDay(tester, 2);
    expect(_inPanel('Total sales ETB 12,480.00'), findsOneWidget);
    expect(_inPanel('Net profit'), findsNothing);
  });

  for (final lang in ['am', 'om']) {
    testWidgets('[$lang] the tapped-bar panel fits', (tester) async {
      await _pump(tester, role: 'OWNER', lang: lang);
      await _tapDay(tester, 2);
      expect(tester.takeException(), isNull);
      expect(_inPanel('12,480.00'), findsOneWidget);
    });
  }
}
