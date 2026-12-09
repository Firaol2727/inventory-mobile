// The Stock tab's category filter: a chip per category with its number of products.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/screens/inventory_screen.dart';

Map<String, dynamic> _product(
  String name, {
  String? categoryId,
  Map? category,
}) => {
  'id': name,
  'name': name,
  'sku': name.toUpperCase(),
  'quantity': 10,
  'reorderLevel': 2,
  'sellingPrice': '20.00',
  'costPrice': '12.00',
  'categoryId': ?categoryId,
  'category': ?category,
};

final _categories = [
  {'id': 'c1', 'name': 'Drinks'},
  {'id': 'c2', 'name': 'Bakery'},
  {'id': 'c3', 'name': 'Snacks'},
];

final _products = [
  // The API sends categoryId and the category; either is enough.
  _product('Water', category: {'id': 'c1', 'name': 'Drinks'}),
  _product('Juice', categoryId: 'c1'),
  _product('Bread', categoryId: 'c2', category: {'id': 'c2', 'name': 'Bakery'}),
  _product('Loose item'),
];

Future<void> _pump(
  WidgetTester tester, {
  String lang = 'en',
  Size size = const Size(400, 800),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final state = AppState(ApiClient(baseUrl: 'http://localhost'), TokenStore())
    ..products = List.of(_products)
    ..categories = List.of(_categories);
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(lang),
      localizationsDelegates: KooLocalizations.delegates,
      supportedLocales: KooLocalizations.supportedLocales,
      home: Scaffold(body: InventoryScreen(state: state)),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _chip(String label) => find.widgetWithText(ChoiceChip, label);

String _countOn(WidgetTester tester, String label) {
  final texts = tester
      .widgetList<Text>(
        find.descendant(of: _chip(label), matching: find.byType(Text)),
      )
      .map((t) => t.data)
      .toList();
  return texts.last!;
}

Future<void> _tapChip(WidgetTester tester, String label) async {
  await tester.ensureVisible(_chip(label));
  await tester.tap(_chip(label));
  await tester.pumpAndSettle();
}

List<String> _shownProducts() => [
  for (final name in ['Water', 'Juice', 'Bread', 'Loose item'])
    if (find.text(name).evaluate().isNotEmpty) name,
];

void main() {
  test('a product without categoryId falls back to its category', () {
    expect(productCategoryId(_products[0]), 'c1');
    expect(productCategoryId(_products[1]), 'c1');
    expect(productCategoryId(_products[3]), '');
  });

  testWidgets('each category shows how many products it has', (tester) async {
    await _pump(tester);
    expect(_countOn(tester, 'All'), '4');
    expect(_countOn(tester, 'Drinks'), '2');
    expect(_countOn(tester, 'Bakery'), '1');
    expect(_countOn(tester, 'Snacks'), '0');
    expect(_countOn(tester, 'Uncategorised'), '1');
  });

  testWidgets('picking a category shows only its products', (tester) async {
    await _pump(tester);
    expect(_shownProducts(), ['Water', 'Juice', 'Bread', 'Loose item']);

    await _tapChip(tester, 'Drinks');
    expect(_shownProducts(), ['Water', 'Juice']);

    await _tapChip(tester, 'Uncategorised');
    expect(_shownProducts(), ['Loose item']);

    await _tapChip(tester, 'Snacks');
    expect(_shownProducts(), isEmpty);
    expect(find.text('No products in this category yet.'), findsOneWidget);

    await _tapChip(tester, 'All');
    expect(_shownProducts(), hasLength(4));
  });

  testWidgets('the category works together with the search', (tester) async {
    await _pump(tester);
    await _tapChip(tester, 'Drinks');
    await tester.enterText(find.byType(TextField), 'jui');
    await tester.pumpAndSettle();
    expect(_shownProducts(), ['Juice']);
    // Counts stay the category totals while searching.
    expect(_countOn(tester, 'Drinks'), '2');
  });

  for (final lang in ['am', 'om']) {
    testWidgets('[$lang] the category chips fit on a 320px phone', (
      tester,
    ) async {
      await _pump(tester, lang: lang, size: const Size(320, 640));
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('category-filter')), findsOneWidget);
    });
  }
}
