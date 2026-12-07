import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/screens/reports_screen.dart';
import 'package:koo/screens/staff_performance_screen.dart';

class _FakeApi extends ApiClient {
  _FakeApi() : super(baseUrl: 'http://localhost');
  final calls = <Map<String, String>?>[];

  @override
  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    if (path == '/reports/sales') {
      return {
        'summary': {'transactions': 0, 'units': 0, 'revenue': 0},
        'rows': [],
        'series': [],
      };
    }
    expect(path, '/reports/staff');
    calls.add(query);
    return {
      'totals': {'transactions': 3, 'revenue': 55, 'profit': 31},
      'people': [
        {
          'name': 'Abebe',
          'role': 'SALES',
          'transactions': 2,
          'revenue': 45,
          'profit': 25,
        },
        {
          'name': 'Bontu',
          'role': 'SALES',
          'former': true,
          'transactions': 1,
          'revenue': 10,
          'profit': 6,
        },
        {
          'name': 'Owner',
          'role': 'OWNER',
          'isYou': true,
          'transactions': 0,
          'revenue': 0,
          'profit': 0,
        },
      ],
    };
  }
}

void main() {
  testWidgets('shows totals and each person, and switches period', (
    tester,
  ) async {
    final api = _FakeApi();
    // Thursday 10 Dec 2026, so the week starts Monday 7 Dec.
    final now = DateTime(2026, 12, 10, 15);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: KooLocalizations.delegates,
        supportedLocales: KooLocalizations.supportedLocales,
        home: StaffPerformanceScreen(
          state: AppState(api, TokenStore()),
          now: () => now,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Today, 10 Dec'), findsOneWidget);
    expect(
      api.calls.single!['from'],
      DateTime(2026, 12, 10).toUtc().toIso8601String(),
    );
    expect(
      api.calls.single!['to'],
      DateTime(2026, 12, 11).toUtc().toIso8601String(),
    );

    expect(find.text('3 sales'), findsOneWidget);
    expect(find.text('Abebe'), findsOneWidget);
    expect(find.text('2 sales'), findsOneWidget);
    expect(find.text('1 sale'), findsOneWidget);
    expect(find.text('Left shop'), findsOneWidget);
    expect(find.text('You'), findsOneWidget);
    expect(find.textContaining('Profit'), findsNWidgets(4));

    await tester.tap(find.text('This week'));
    await tester.pumpAndSettle();
    expect(find.text('7 Dec – 13 Dec'), findsOneWidget);
    expect(
      api.calls.last!['from'],
      DateTime(2026, 12, 7).toUtc().toIso8601String(),
    );

    await tester.tap(find.text('This month'));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    expect(api.calls.last!['to'], DateTime(2027, 1).toUtc().toIso8601String());
    expect(api.calls, hasLength(3));
  });

  testWidgets('Reports tab links owners to staff performance', (tester) async {
    final api = _FakeApi();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: KooLocalizations.delegates,
        supportedLocales: KooLocalizations.supportedLocales,
        home: Scaffold(
          body: ReportsScreen(
            state: AppState(api, TokenStore())..role = 'OWNER',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Sales by staff'),
      200,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    await tester.ensureVisible(find.text('Sales by staff'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sales by staff'));
    await tester.pumpAndSettle();
    expect(find.text('Staff performance'), findsOneWidget);
    expect(find.text('Abebe'), findsOneWidget);
  });

  testWidgets('sales staff do not get the shortcut', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: KooLocalizations.delegates,
        supportedLocales: KooLocalizations.supportedLocales,
        home: Scaffold(
          body: ReportsScreen(
            state: AppState(_FakeApi(), TokenStore())..role = 'SALES',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sales by staff'), findsNothing);
  });
}
