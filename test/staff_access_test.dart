import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/screens/inventory_screen.dart';
import 'package:koo/screens/shops_screen.dart';

final _products = [
  {
    'id': 'p1',
    'name': 'Water 1L',
    'sku': 'W-1',
    'quantity': 3,
    'reorderLevel': 5,
    'sellingPrice': '10.00',
    'costPrice': '4.00',
    'category': {'name': 'Drinks'},
  },
];

AppState _state({required String role, int owned = 0}) =>
    AppState(ApiClient(baseUrl: 'http://localhost'), TokenStore())
      ..role = role
      ..ownedShopCount = owned
      ..products = _products
      ..shops = [
        {
          'id': 's1',
          'name': 'Piassa store',
          'role': role,
          'current': true,
          'subscription': {'status': 'active'},
        },
      ];

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    localizationsDelegates: KooLocalizations.delegates,
    supportedLocales: KooLocalizations.supportedLocales,
    home: Scaffold(body: child),
  ),
);

void main() {
  testWidgets('sales staff see stock but cannot change it', (tester) async {
    await _pump(tester, InventoryScreen(state: _state(role: 'SALES')));

    expect(find.text('Stock'), findsOneWidget);
    expect(find.text('Water 1L'), findsOneWidget);
    expect(find.text('LOW'), findsOneWidget);
    expect(find.byTooltip('Add product'), findsNothing);

    await tester.tap(find.text('Water 1L'));
    await tester.pumpAndSettle();
    expect(find.text('On hand'), findsOneWidget);
    expect(find.text('Reorder at'), findsOneWidget);
    expect(find.text('Cost'), findsNothing);
    expect(find.text('Edit product'), findsNothing);
    expect(find.text('Adjust stock'), findsNothing);
    expect(find.text('View stock history'), findsNothing);
    expect(find.textContaining('Running low'), findsOneWidget);
  });

  testWidgets('owners keep the full inventory controls', (tester) async {
    await _pump(
      tester,
      InventoryScreen(state: _state(role: 'OWNER', owned: 1)),
    );

    expect(find.text('Inventory'), findsOneWidget);
    expect(find.byTooltip('Add product'), findsOneWidget);
    await tester.tap(find.text('Water 1L'));
    await tester.pumpAndSettle();
    expect(find.text('Cost'), findsOneWidget);
    expect(find.text('Edit product'), findsOneWidget);
  });

  testWidgets('sales staff get no Add shop button', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: KooLocalizations.delegates,
        supportedLocales: KooLocalizations.supportedLocales,
        home: ShopsScreen(state: _state(role: 'SALES')),
      ),
    );
    expect(find.text('Add shop'), findsNothing);
    expect(
      find.textContaining('Only shop owners can add shops'),
      findsOneWidget,
    );
  });

  testWidgets('owners can add a shop', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: KooLocalizations.delegates,
        supportedLocales: KooLocalizations.supportedLocales,
        home: ShopsScreen(state: _state(role: 'OWNER', owned: 1)),
      ),
    );
    expect(find.text('Add shop'), findsOneWidget);
  });
}
