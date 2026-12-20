/// What happened when a scanned barcode was added to a sale.
enum ScanOutcome {
  /// One unit of the product was added to the sale.
  added,

  /// No product in the shop has this code as its SKU.
  notFound,

  /// The product exists but has no stock left.
  outOfStock,

  /// The sale already holds all the stock of the product.
  maxInSale,
}

class ScanResult {
  const ScanResult(this.outcome, {this.product, this.count = 0});
  final ScanOutcome outcome;

  /// The product the code matched, or null when [outcome] is [ScanOutcome.notFound].
  final Map? product;

  /// Units of the product in the sale after the scan (for [ScanOutcome.added]), or the stock
  /// limit that was reached (for [ScanOutcome.maxInSale]).
  final int count;
}

/// The product whose SKU is [code], ignoring case and spaces around it, or null.
/// The label barcode holds the SKU (see the Print labels button on the Stock tab).
Map? productForScannedCode(List<dynamic> products, String code) {
  final wanted = code.trim().toLowerCase();
  if (wanted.isEmpty) return null;
  for (final raw in products) {
    final item = raw as Map;
    if ('${item['sku']}'.trim().toLowerCase() == wanted) return item;
  }
  return null;
}

/// Adds one unit of the product with SKU [code] to [cart] (product id -> units in the sale),
/// without going above the product's stock, like the plus button does.
ScanResult addScannedProduct(
  Map<String, int> cart,
  List<dynamic> products,
  String code,
) {
  final product = productForScannedCode(products, code);
  if (product == null) return const ScanResult(ScanOutcome.notFound);
  final stock = (num.tryParse('${product['quantity']}') ?? 0).toInt();
  if (stock <= 0) return ScanResult(ScanOutcome.outOfStock, product: product);
  final id = '${product['id']}';
  final count = cart[id] ?? 0;
  if (count >= stock) {
    return ScanResult(ScanOutcome.maxInSale, product: product, count: stock);
  }
  cart[id] = count + 1;
  return ScanResult(ScanOutcome.added, product: product, count: count + 1);
}
