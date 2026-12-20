import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/screens/records_screen.dart';
import 'package:koo/widgets/common.dart';

class _MemoryTokens extends TokenStore {
  String? token;
  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String value) async => token = value;
  @override
  Future<void> delete() async => token = null;
}

/// Answers the list screens from memory and remembers which days were asked for.
class _FakeState extends AppState {
  _FakeState()
    : super(
        ApiClient(baseUrl: 'http://localhost')..token = 't',
        _MemoryTokens(),
      ) {
    role = 'OWNER';
  }
  final asked = <(DateTime, DateTime)>[];
  List<Map<String, dynamic>> fakePurchases = [];
  List<Map<String, dynamic>> fakeExpenses = [];

  @override
  Future<List<Map<String, dynamic>>> loadPurchases(
    DateTime from,
    DateTime to,
  ) async {
    asked.add((from, to));
    return fakePurchases;
  }

  @override
  Future<List<Map<String, dynamic>>> loadExpenses(
    DateTime from,
    DateTime to,
  ) async {
    asked.add((from, to));
    return fakeExpenses;
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: locale,
      localizationsDelegates: KooLocalizations.delegates,
      supportedLocales: KooLocalizations.supportedLocales,
      home: child,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  final today = DateTime(2026, 12, 10);

  test('quick periods cover the right days', () {
    DateTimeRange range(RecordsPeriod p) => recordsRange(p, today);
    expect(range(RecordsPeriod.today).start, DateTime(2026, 12, 10));
    expect(range(RecordsPeriod.today).end, DateTime(2026, 12, 10));
    expect(range(RecordsPeriod.last7Days).start, DateTime(2026, 12, 4));
    expect(range(RecordsPeriod.thisMonth).start, DateTime(2026, 12, 1));
    expect(range(RecordsPeriod.lastMonth).start, DateTime(2026, 11, 1));
    expect(range(RecordsPeriod.lastMonth).end, DateTime(2026, 11, 30));
    // January's "last month" is the previous December.
    final jan = recordsRange(RecordsPeriod.lastMonth, DateTime(2027, 1, 5));
    expect(jan.start, DateTime(2026, 12, 1));
    expect(jan.end, DateTime(2026, 12, 31));
  });

  test('days in shop count calendar days since stock arrived', () {
    final now = DateTime(2026, 12, 10, 9);
    expect(daysInShop(DateTime(2026, 12, 10, 8), now), 0);
    expect(daysInShop(DateTime(2026, 12, 9, 23), now), 1);
    expect(daysInShop(DateTime(2026, 11, 10), now), 30);
    expect(daysInShop(DateTime(2026, 12, 11), now), 0);
    // The last purchase wins over the date the product was added.
    final since = stockSince({
      'createdAt': '2026-01-01T08:00:00.000Z',
      'lastPurchasedAt': '2026-11-20T08:00:00.000Z',
    });
    expect(since!.month, 11);
    expect(stockSince({'createdAt': '2026-01-01T08:00:00.000Z'})!.month, 1);
    expect(stockSince({}), isNull);
  });

  testWidgets('purchases: total leaves out voided ones and items open on tap', (
    tester,
  ) async {
    final state = _FakeState()
      ..fakePurchases = [
        {
          'supplier': 'Merkato Wholesale',
          'status': 'RECEIVED',
          'totalAmount': '2850.00',
          'createdAt': '2026-12-09T08:00:00.000Z',
          'receivedBy': 'Almaz Tesfaye',
          'items': [
            {
              'quantity': 30,
              'unitCost': '95.00',
              'lineTotal': '2850.00',
              'product': {'name': 'Sugar 1kg'},
            },
          ],
        },
        {
          'supplier': null,
          'status': 'VOIDED',
          'totalAmount': '500.00',
          'createdAt': '2026-12-08T08:00:00.000Z',
          'items': [],
        },
      ];
    await _pump(tester, PurchasesScreen(state: state, today: today));

    expect(state.asked.single, (DateTime(2026, 12, 1), DateTime(2026, 12, 10)));
    expect(find.text('ETB 2,850.00'), findsNWidgets(2)); // total and the row
    expect(find.text('1 purchase'), findsOneWidget);
    expect(find.text('Voided'), findsOneWidget);
    expect(find.text('No supplier'), findsOneWidget);
    expect(find.text('by Almaz Tesfaye'), findsOneWidget);
    expect(find.text('30 × Sugar 1kg'), findsNothing);

    await tester.tap(find.text('Merkato Wholesale'));
    await tester.pumpAndSettle();
    expect(find.text('30 × Sugar 1kg'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('records-lastMonth')));
    await tester.pumpAndSettle();
    expect(state.asked.last, (DateTime(2026, 11, 1), DateTime(2026, 11, 30)));
    expect(find.text('1 Nov – 30 Nov 2026'), findsOneWidget);
  });

  testWidgets('expenses: total, split by category, empty period', (
    tester,
  ) async {
    final state = _FakeState()
      ..fakeExpenses = [
        {
          'description': 'Rent',
          'category': 'Rent',
          'amount': '3000.00',
          'createdAt': '2026-12-02T08:00:00.000Z',
          'recordedBy': 'Almaz Tesfaye',
        },
        {
          'description': 'Taxi to Merkato',
          'category': null,
          'amount': '250.50',
          'createdAt': '2026-12-05T08:00:00.000Z',
        },
      ];
    await _pump(tester, ExpensesScreen(state: state, today: today));

    expect(
      tester.widget<Text>(find.byKey(const ValueKey('records-total'))).data,
      'ETB 3,250.50',
    );
    expect(find.text('2 expenses'), findsOneWidget);
    expect(find.text('By category'), findsOneWidget);
    expect(find.text('General'), findsOneWidget);
    expect(find.text('− ETB 250.50'), findsOneWidget);

    state.fakeExpenses = [];
    await tester.tap(find.byKey(const ValueKey('records-today')));
    await tester.pumpAndSettle();
    expect(state.asked.last, (today, today));
    expect(find.text('No expenses in this period'), findsOneWidget);
  });

  testWidgets('screens read well in Amharic and Afaan Oromo', (tester) async {
    for (final locale in const [Locale('am'), Locale('om')]) {
      await _pump(
        tester,
        PurchasesScreen(state: _FakeState(), today: today),
        locale: locale,
      );
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('records-total')), findsOneWidget);
    }
  });
}
