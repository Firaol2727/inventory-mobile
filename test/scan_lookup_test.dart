import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/scan_lookup.dart';

// Adding a scanned barcode (the product's SKU) to a sale.

Map<String, dynamic> _product(String id, String sku, Object? quantity) => {
  'id': id,
  'name': 'Product $id',
  'sku': sku,
  'quantity': quantity,
};

void main() {
  final products = [
    _product('p1', 'WATER-500', 3),
    _product('p2', 'JUICE-1L', '2'),
    _product('p3', 'SOLD-OUT', 0),
  ];

  test('finds a product by SKU ignoring case and spaces', () {
    expect(productForScannedCode(products, 'water-500')?['id'], 'p1');
    expect(productForScannedCode(products, '  JUICE-1L \n')?['id'], 'p2');
  });

  test('does not match part of a SKU, or an empty code', () {
    expect(productForScannedCode(products, 'WATER'), isNull);
    expect(productForScannedCode(products, ''), isNull);
    expect(productForScannedCode(products, '   '), isNull);
  });

  test('each scan adds one unit', () {
    final cart = <String, int>{};
    final first = addScannedProduct(cart, products, 'WATER-500');
    expect(first.outcome, ScanOutcome.added);
    expect(first.count, 1);
    final second = addScannedProduct(cart, products, 'water-500');
    expect(second.count, 2);
    expect(cart, {'p1': 2});
  });

  test('stops at the stock level', () {
    final cart = {'p2': 2};
    final result = addScannedProduct(cart, products, 'JUICE-1L');
    expect(result.outcome, ScanOutcome.maxInSale);
    expect(result.count, 2);
    expect(cart, {'p2': 2});
  });

  test('reports products that are out of stock or unknown', () {
    final cart = <String, int>{};
    final soldOut = addScannedProduct(cart, products, 'SOLD-OUT');
    expect(soldOut.outcome, ScanOutcome.outOfStock);
    expect(soldOut.product?['id'], 'p3');
    final unknown = addScannedProduct(cart, products, '123456');
    expect(unknown.outcome, ScanOutcome.notFound);
    expect(unknown.product, isNull);
    expect(cart, isEmpty);
  });
}
