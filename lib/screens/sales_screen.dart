import 'package:flutter/material.dart';
import '../widgets/product_photo.dart';
import '../core/api_client.dart';
import '../core/app_state.dart';
import '../core/scan_lookup.dart';
import '../l10n/l10n.dart';
import '../widgets/common.dart';
import 'barcode_scanner_screen.dart';
import 'requested_items_screen.dart';

/// Label shown for a payment method code sent by the server.
String _paymentLabel(AppLocalizations l10n, String code) => switch (code) {
  'CASH' => l10n.salesPaymentCash,
  'CARD' => l10n.salesPaymentCard,
  'MOBILE_MONEY' => l10n.salesPaymentMobileMoney,
  'CREDIT' => l10n.salesPaymentCredit,
  'OTHER' => l10n.salesPaymentOther,
  _ => code.replaceAll('_', ' '),
};

class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key, required this.state});
  final AppState state;
  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  // Status code to filter by; 'ALL' shows every sale.
  String _filter = 'ALL';
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filters = {
      'ALL': l10n.salesFilterAll,
      'COMPLETED': l10n.salesFilterCompleted,
      'VOIDED': l10n.salesFilterVoided,
    };
    final filtered = widget.state.sales
        .where((raw) => _filter == 'ALL' || (raw as Map)['status'] == _filter)
        .toList();
    final today = DateTime.now();
    final todaySales = widget.state.sales.where((raw) {
      final date = DateTime.tryParse('${(raw as Map)['createdAt']}')?.toLocal();
      return date != null &&
          date.year == today.year &&
          date.month == today.month &&
          date.day == today.day &&
          raw['status'] == 'COMPLETED';
    }).toList();
    final total = todaySales.fold<double>(
      0,
      (sum, raw) => sum + asDouble((raw as Map)['totalAmount']),
    );
    return Column(
      children: [
        PageHeader(
          title: l10n.tabSales,
          subtitle: l10n.salesTodaySummary(todaySales.length, money(total)),
          action: IconButton.filled(
            onPressed: () => _checkout(context),
            icon: const Icon(Icons.add_rounded),
            tooltip: l10n.salesNewSale,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          // Wrap, not Row: longer Amharic/Oromo labels go to a second line.
          child: Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final filter in filters.entries)
                  ChoiceChip(
                    label: Text(filter.value),
                    selected: _filter == filter.key,
                    onSelected: (_) => setState(() => _filter = filter.key),
                    selectedColor: const Color(0xffdcefeb),
                    checkmarkColor: green,
                  ),
              ],
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: widget.state.refresh,
            child: filtered.isEmpty
                ? ListView(
                    children: [
                      const SizedBox(height: 70),
                      EmptyState(
                        title: l10n.salesEmptyTitle,
                        message: l10n.salesEmptyMessage,
                        icon: Icons.point_of_sale_rounded,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: PrimaryButton(
                          label: l10n.salesStartSale,
                          icon: Icons.add_rounded,
                          onPressed: () => _checkout(context),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 26),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 9),
                    itemBuilder: (context, index) {
                      final sale = Map<String, dynamic>.from(
                        filtered[index] as Map,
                      );
                      return _SaleCard(
                        sale: sale,
                        onVoid: () => _confirmVoid(context, sale),
                        showVoid: widget.state.isOwner,
                        onRetry: () => _retryOffline(context, sale),
                        onRemove: widget.state.isOwner
                            ? () => _confirmRemoveOffline(context, sale)
                            : null,
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Future<void> _checkout(BuildContext context) async {
    if (widget.state.products.isEmpty) {
      showMessage(context, context.l10n.salesNeedProducts, error: true);
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _CheckoutFormSheet(state: widget.state, parentContext: context),
    );
  }

  Future<void> _retryOffline(
    BuildContext context,
    Map<String, dynamic> sale,
  ) async {
    final l10n = context.l10n;
    final problem = await widget.state.retryPendingSale('${sale['clientRef']}');
    if (!context.mounted) return;
    showMessage(
      context,
      problem ?? l10n.offlineSyncDone,
      error: problem != null,
    );
  }

  Future<void> _confirmRemoveOffline(
    BuildContext context,
    Map<String, dynamic> sale,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.offlineRemoveTitle),
        content: Text(context.l10n.offlineRemoveMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.remove),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    await widget.state.discardPendingSale('${sale['clientRef']}');
    if (context.mounted) showMessage(context, context.l10n.offlineRemoved);
  }

  Future<void> _confirmVoid(
    BuildContext context,
    Map<String, dynamic> sale,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.salesVoidTitle),
        content: Text(
          context.l10n.salesVoidMessage('${sale['receiptNumber']}'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.salesKeepSale),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.salesVoidSale),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    await performAction(context, widget.state, () async {
      await widget.state.api.post('/sales/${sale['id']}/void');
      await widget.state.refresh();
    }, success: context.l10n.salesVoidDone);
  }
}

class _SaleCard extends StatelessWidget {
  const _SaleCard({
    required this.sale,
    required this.onVoid,
    required this.showVoid,
    required this.onRetry,
    this.onRemove,
  });
  final Map<String, dynamic> sale;
  final VoidCallback onVoid;
  final bool showVoid;

  /// For a sale recorded offline that the server refused.
  final VoidCallback onRetry;

  /// Deletes a sale recorded offline (owners only).
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final voided = sale['status'] == 'VOIDED';
    final pending = sale['pending'] == true;
    final syncError = sale['syncError'] as String?;
    const amber = Color(0xffa25d0f);
    const red = Color(0xff9c3f3a);
    final items = sale['items'] as List? ?? [];
    final seller = saleSellerLabel(sale);
    final discount = asDouble(sale['discount']);
    final largeText = MediaQuery.textScalerOf(context).scale(10) > 13;
    final amount = Text(
      money(sale['totalAmount']),
      style: const TextStyle(
        color: ink,
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    );
    return SurfaceCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 41,
                height: 41,
                decoration: BoxDecoration(
                  color: voided
                      ? const Color(0xfff1f1ef)
                      : const Color(0xffeaf3f1),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  pending
                      ? Icons.cloud_upload_outlined
                      : Icons.receipt_long_outlined,
                  color: voided ? muted : (pending ? amber : green),
                  size: 19,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // The date and seller are what a shopkeeper recognises;
                    // the long receipt code is secondary.
                    Text(
                      seller != null
                          ? l10n.salesDateSoldBy(
                              dateLabel(sale['createdAt']),
                              seller,
                            )
                          : dateLabel(sale['createdAt']),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${sale['receiptNumber']}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              if (!largeText) amount,
            ],
          ),
          // With large text the amount would take half the row and squeeze
          // the date, so it moves to its own line.
          if (largeText)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: amount,
              ),
            ),
          if (items.isNotEmpty) ...[
            const Divider(height: 20, color: line),
            ...items.map((raw) {
              final lineItem = raw as Map;
              final product = lineItem['product'] as Map?;
              final name = '${product?['name'] ?? l10n.itemFallback}';
              final qty = asNum(lineItem['quantity']);
              return Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$name × $qty',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: voided ? muted : ink,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      money(lineItem['lineTotal']),
                      style: TextStyle(
                        color: muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (discount > 0)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.salesDiscount,
                        style: const TextStyle(color: muted, fontSize: 12),
                      ),
                    ),
                    Text(
                      '− ${money(discount)}',
                      style: const TextStyle(
                        color: muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          if (syncError != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                l10n.offlineSyncError(syncError),
                style: const TextStyle(
                  color: red,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const Divider(height: 20, color: line),
          Row(
            children: [
              if (pending)
                _Chip(
                  label: l10n.offlinePendingChip,
                  color: syncError != null ? red : amber,
                  background: syncError != null
                      ? const Color(0xfffbeceb)
                      : const Color(0xfffff3e2),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: voided
                        ? const Color(0xfff0f1ef)
                        : const Color(0xffe9f4ec),
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: Text(
                    (voided
                            ? l10n.salesFilterVoided
                            : _paymentLabel(l10n, '${sale['paymentMethod']}'))
                        .toUpperCase(),
                    style: TextStyle(
                      color: voided ? muted : green,
                      fontSize: 9,
                      letterSpacing: .4,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              const Spacer(),
              if (showVoid && !voided && !pending)
                TextButton.icon(
                  onPressed: onVoid,
                  icon: const Icon(Icons.undo_rounded, size: 17),
                  label: Text(l10n.salesVoid),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xffac5149),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
            ],
          ),
          // Own line: these buttons don't fit next to the chip on small phones.
          if (pending && (syncError != null || onRemove != null))
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Wrap(
                spacing: 4,
                children: [
                  if (pending && syncError != null)
                    TextButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh_rounded, size: 17),
                      label: Text(l10n.offlineTryAgain),
                      style: TextButton.styleFrom(
                        foregroundColor: green,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  if (pending && onRemove != null)
                    TextButton(
                      onPressed: onRemove,
                      style: TextButton.styleFrom(
                        foregroundColor: red,
                        visualDensity: VisualDensity.compact,
                      ),
                      child: Text(l10n.remove),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.color,
    required this.background,
  });
  final String label;
  final Color color, background;
  @override
  Widget build(BuildContext context) => Flexible(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Text(
        label.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 9,
          letterSpacing: .4,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    this.strong = false,
  });
  final String label, value;
  final bool strong;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: TextStyle(
            color: strong ? ink : muted,
            fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
      Text(
        value,
        style: TextStyle(
          color: strong ? green : ink,
          fontWeight: FontWeight.w800,
          fontSize: strong ? 18 : 14,
        ),
      ),
    ],
  );
}

class _CheckoutSheet extends StatelessWidget {
  const _CheckoutSheet({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .92,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xfff7f8f7),
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            15,
            20,
            MediaQuery.viewInsetsOf(context).bottom + 22,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 39,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xffd6dcda),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  color: ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 17),
              child,
            ],
          ),
        ),
      ),
    ),
  );
}

class _CheckoutFormSheet extends StatefulWidget {
  const _CheckoutFormSheet({required this.state, required this.parentContext});
  final AppState state;
  final BuildContext parentContext;
  @override
  State<_CheckoutFormSheet> createState() => _CheckoutFormSheetState();
}

class _CheckoutFormSheetState extends State<_CheckoutFormSheet> {
  final Map<String, int> _cart = {};
  final _discount = TextEditingController(text: '0');
  final _productSearch = TextEditingController();
  String _payment = 'CASH';

  @override
  void dispose() {
    _discount.dispose();
    _productSearch.dispose();
    super.dispose();
  }

  /// Opens the camera. Each barcode read adds one unit of the product with that SKU to the sale.
  void _openScanner() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => BarcodeScannerScreen(onCode: _onScanned),
      ),
    );
  }

  ScanFeedback _onScanned(String code) {
    final l10n = context.l10n;
    late ScanResult result;
    setState(
      () => result = addScannedProduct(_cart, widget.state.products, code),
    );
    final name = '${result.product?['name']}';
    return switch (result.outcome) {
      ScanOutcome.added => ScanFeedback(
        l10n.salesScanAdded(name, result.count),
      ),
      ScanOutcome.notFound => ScanFeedback(
        l10n.salesScanNotFound(code.trim()),
        error: true,
      ),
      ScanOutcome.outOfStock => ScanFeedback(
        l10n.salesScanOutOfStock(name),
        error: true,
      ),
      ScanOutcome.maxInSale => ScanFeedback(
        l10n.salesScanMaxInSale(name, result.count),
        error: true,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final available = widget.state.products
        .where((raw) => asNum((raw as Map)['quantity']) > 0)
        .toList();
    final query = _productSearch.text.trim().toLowerCase();
    final selectedProducts = available.where((raw) {
      return _cart.containsKey('${(raw as Map)['id']}');
    });
    // Best sellers first; products that haven't sold recently follow by name.
    final rank = {
      for (final (index, id) in widget.state.topProductIds.indexed) id: index,
    };
    int byRank(dynamic a, dynamic b) {
      final ra = rank['${(a as Map)['id']}'];
      final rb = rank['${(b as Map)['id']}'];
      if (ra != null && rb != null) return ra.compareTo(rb);
      if (ra != null) return -1;
      if (rb != null) return 1;
      return '${a['name']}'.toLowerCase().compareTo(
        '${b['name']}'.toLowerCase(),
      );
    }

    final notInCart =
        available
            .where((raw) => !_cart.containsKey('${(raw as Map)['id']}'))
            .toList()
          ..sort(byRank);
    // Before typing: the 10 best sellers. While typing: match name or item code (SKU).
    final matchingProducts = query.isEmpty
        ? notInCart.take(10)
        : notInCart
              .where((raw) {
                final item = raw as Map;
                return '${item['name']}'.toLowerCase().contains(query) ||
                    '${item['sku']}'.toLowerCase().contains(query);
              })
              .take(20);
    final visibleProducts = [...selectedProducts, ...matchingProducts];
    final subtotal = _cart.entries.fold<double>(0, (sum, entry) {
      final product =
          widget.state.products.firstWhere(
                (raw) => '${(raw as Map)['id']}' == entry.key,
              )
              as Map;
      return sum + asDouble(product['sellingPrice']) * entry.value;
    });
    final discountValue = double.tryParse(_discount.text) ?? 0;
    return _CheckoutSheet(
      title: l10n.salesNewSale,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (available.isEmpty)
            EmptyState(
              title: l10n.salesAllOutOfStock,
              message: l10n.salesReceiveStockFirst,
            ),
          if (available.isNotEmpty) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: TextField(
                    controller: _productSearch,
                    decoration: InputDecoration(
                      labelText: l10n.salesSearchProducts,
                      hintText: l10n.salesSearchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _productSearch.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: l10n.salesClearSearch,
                              onPressed: () {
                                _productSearch.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: _openScanner,
                  tooltip: l10n.salesScanTooltip,
                  icon: const Icon(Icons.qr_code_scanner_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (query.isEmpty && matchingProducts.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  widget.state.topProductIds.isEmpty
                      ? l10n.salesProductsInStock
                      : l10n.salesBestSellers,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            if (visibleProducts.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  query.isEmpty
                      ? l10n.salesSearchPrompt
                      : l10n.salesNoMatch(query),
                  style: const TextStyle(color: muted),
                ),
              ),
            if (query.isNotEmpty && matchingProducts.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OutlinedButton.icon(
                  onPressed: () => showRequestedItemDialog(
                    context,
                    widget.state,
                    initialName: _productSearch.text.trim(),
                  ),
                  icon: const Icon(Icons.playlist_add_rounded, size: 18),
                  label: Text(l10n.salesNotFoundRecordRequest),
                ),
              ),
            ...visibleProducts.map((raw) {
              final item = raw as Map;
              final id = '${item['id']}';
              final count = _cart[id] ?? 0;
              final stock = asNum(item['quantity']);
              return Container(
                margin: const EdgeInsets.only(bottom: 7),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    ProductPhoto(
                      api: widget.state.api,
                      product: item,
                      size: 38,
                      radius: 11,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${item['name']}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: ink,
                            ),
                          ),
                          Text(
                            l10n.salesProductLine(
                              '${item['sku']}',
                              money(item['sellingPrice']),
                              '$stock',
                            ),
                            style: const TextStyle(color: muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: count == 0
                          ? null
                          : () => setState(() {
                              if (count == 1) {
                                _cart.remove(id);
                              } else {
                                _cart[id] = count - 1;
                              }
                            }),
                      tooltip: l10n.remove,
                      icon: const Icon(Icons.remove_circle_outline_rounded),
                    ),
                    Text(
                      '$count',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    IconButton(
                      onPressed: count >= stock
                          ? null
                          : () => setState(() => _cart[id] = count + 1),
                      tooltip: l10n.add,
                      icon: const Icon(Icons.add_circle_rounded, color: green),
                    ),
                  ],
                ),
              );
            }),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _discount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.salesDiscount,
                    prefixText: '− ',
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _payment,
                  decoration: InputDecoration(labelText: l10n.salesPayment),
                  items: [
                    for (final code in const [
                      'CASH',
                      'CARD',
                      'MOBILE_MONEY',
                      'CREDIT',
                      'OTHER',
                    ])
                      DropdownMenuItem(
                        value: code,
                        child: Text(_paymentLabel(l10n, code)),
                      ),
                  ],
                  onChanged: (value) => setState(() => _payment = value!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _PriceRow(label: l10n.salesSubtotal, value: money(subtotal)),
                const SizedBox(height: 8),
                _PriceRow(
                  label: l10n.salesTotalDue,
                  value: money(
                    (subtotal - discountValue).clamp(0, double.infinity),
                  ),
                  strong: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: l10n.salesCompleteSale,
            icon: Icons.check_rounded,
            onPressed:
                _cart.isEmpty || discountValue < 0 || discountValue > subtotal
                ? null
                : () async {
                    final items = Map<String, int>.of(_cart);
                    final paymentMethod = _payment;
                    final parent = widget.parentContext;
                    final state = widget.state;
                    FocusScope.of(context).unfocus();
                    Navigator.pop(context);
                    // Without internet the sale is kept on the phone and sent later.
                    var online = true;
                    try {
                      await state.runAction(() async {
                        online = await state.recordSale(
                          items: items,
                          discount: discountValue,
                          paymentMethod: paymentMethod,
                        );
                      });
                      if (parent.mounted) {
                        showMessage(
                          parent,
                          online ? l10n.salesCompleted : l10n.offlineSavedSale,
                        );
                      }
                    } on ApiException catch (e) {
                      if (parent.mounted) {
                        showMessage(parent, e.message, error: true);
                      }
                    } catch (e) {
                      if (parent.mounted) {
                        showMessage(parent, e.toString(), error: true);
                      }
                    }
                  },
          ),
        ],
      ),
    );
  }
}
