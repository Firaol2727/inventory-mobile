import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/screens/inventory_screen.dart';

// The "Print labels" button on the Stock tab: enabled only when there are products to print.
// The request it sends is checked in product_labels_api_test.dart.

void main() {
  testWidgets('the print button is enabled only when products are shown', (
    tester,
  ) async {
    Future<IconButton> printButton(List<dynamic> products) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final state = AppState(
        ApiClient(baseUrl: 'http://localhost'),
        TokenStore(),
      )..products = products;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: KooLocalizations.delegates,
          supportedLocales: KooLocalizations.supportedLocales,
          home: Scaffold(body: InventoryScreen(state: state)),
        ),
      );
      await tester.pumpAndSettle();
      return tester.widget<IconButton>(
        find.ancestor(
          of: find.byTooltip('Print labels'),
          matching: find.byType(IconButton),
        ),
      );
    }

    final withProducts = await printButton([
      {
        'id': 'p-1',
        'name': 'Water',
        'sku': 'WATER',
        'quantity': 3,
        'reorderLevel': 1,
      },
    ]);
    expect(withProducts.onPressed, isNotNull);

    final empty = await printButton([]);
    expect(empty.onPressed, isNull);
  });
}
