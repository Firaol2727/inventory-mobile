import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../core/api_client.dart';
import '../l10n/l10n.dart';
import '../widgets/product_photo.dart';
import '../core/app_state.dart';
import '../widgets/common.dart';
import 'requested_items_screen.dart';

/// Opens the add/edit product bottom sheet. [initialName] and [requestedItemId]
/// are passed when creating a product from a customer request.
Future<void> showProductFormSheet(
  BuildContext context,
  AppState state, {
  Map<String, dynamic>? product,
  String? initialName,
  String? requestedItemId,
}) async {
  if (product == null && state.categories.isEmpty) {
    showMessage(context, context.l10n.inventoryNeedCategory, error: true);
    return;
  }
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _ProductFormSheet(
      state: state,
      parentContext: context,
      product: product,
      initialName: initialName,
      requestedItemId: requestedItemId,
    ),
  );
}

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key, required this.state});
  final AppState state;
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _search = TextEditingController();
  bool _lowOnly = false;

  /// The category chip picked: null for all, '' for products without one.
  String? _categoryId;

  /// True while the labels PDF is being made, so a second tap does nothing.
  bool _printing = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Asks the shop owner whether to include the selling price on the barcode labels,
  /// then creates and shares the PDF. Staff print with price directly.
  Future<void> _requestPrintLabels(
    BuildContext context,
    List<String> productIds,
  ) async {
    var includePrice = true;
    if (widget.state.isOwner) {
      final chosen = await showDialog<bool>(
        context: context,
        builder: (_) => _PrintLabelsDialog(count: productIds.length),
      );
      if (chosen == null || !context.mounted) return;
      includePrice = chosen;
    }
    await _printLabels(context, productIds, includePrice: includePrice);
  }

  /// Makes a PDF of shelf labels for the products on screen and shares it (print, save or send).
  Future<void> _printLabels(
    BuildContext context,
    List<String> productIds, {
    bool includePrice = true,
  }) async {
    final l10n = context.l10n;
    final box = context.findRenderObject() as RenderBox?;
    setState(() => _printing = true);
    try {
      final bytes = await widget.state.downloadProductLabels(
        productIds,
        includePrice: includePrice,
      );
      final directory = await getTemporaryDirectory();
      final stamp = DateTime.now().toIso8601String().substring(0, 10);
      final file = File('${directory.path}/Koo-product-labels-$stamp.pdf');
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'application/pdf')],
          subject: l10n.inventoryLabelsShareText,
          text: l10n.inventoryLabelsShareText,
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } on ApiException catch (e) {
      if (context.mounted) showMessage(context, e.message, error: true);
    } catch (e) {
      if (context.mounted) showMessage(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = widget.state.categories.whereType<Map>().toList();
    // How many products each category has, whatever the search or low-stock filter.
    final counts = <String, int>{};
    for (final raw in widget.state.products) {
      final id = productCategoryId(raw as Map);
      counts[id] = (counts[id] ?? 0) + 1;
    }
    final uncategorised = counts[''] ?? 0;
    // A category deleted since it was picked (or emptied, for "uncategorised") shows all again.
    final selected = switch (_categoryId) {
      '' when uncategorised > 0 => '',
      final String id when categories.any((c) => '${c['id']}' == id) => id,
      _ => null,
    };
    final filtered = widget.state.products.where((raw) {
      final item = raw as Map;
      final query = _search.text.trim().toLowerCase();
      final matches =
          query.isEmpty ||
          '${item['name']} ${item['sku']}'.toLowerCase().contains(query);
      final low = asNum(item['quantity']) <= asNum(item['reorderLevel']);
      final inCategory =
          selected == null || productCategoryId(item) == selected;
      return matches && inCategory && (!_lowOnly || low);
    }).toList();
    final lowCount = widget.state.products.where((raw) {
      final item = raw as Map;
      return asNum(item['quantity']) <= asNum(item['reorderLevel']);
    }).length;
    final isOwner = widget.state.isOwner;
    final l10n = context.l10n;
    return Column(
      children: [
        PageHeader(
          title: isOwner ? l10n.inventoryTitleOwner : l10n.tabStock,
          subtitle: l10n.inventorySummary(
            widget.state.products.length,
            lowCount,
          ),
          // Everyone can record requested items and print labels; only the owner adds products.
          action: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Badge(
                isLabelVisible: widget.state.pendingRequestCount > 0,
                label: Text('${widget.state.pendingRequestCount}'),
                child: IconButton.outlined(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          RequestedItemsScreen(state: widget.state),
                    ),
                  ),
                  icon: const Icon(Icons.playlist_add_outlined),
                  tooltip: l10n.inventoryRequestedTooltip,
                ),
              ),
              const SizedBox(width: 8),
              IconButton.outlined(
                onPressed: _printing || filtered.isEmpty
                    ? null
                    : () => _requestPrintLabels(context, [
                        for (final raw in filtered) '${(raw as Map)['id']}',
                      ]),
                icon: _printing
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.print_outlined),
                tooltip: l10n.inventoryPrintLabels,
              ),
              // Sales staff can look up stock but only the owner changes it.
              if (isOwner) ...[
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: () => _showProductForm(context),
                  icon: const Icon(Icons.add_rounded),
                  tooltip: l10n.inventoryAddProduct,
                ),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: l10n.inventorySearchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              // Flexible so a long translation shortens instead of overflowing small phones.
              Flexible(
                child: FilterChip(
                  selected: _lowOnly,
                  label: Text(
                    l10n.inventoryLowStock,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  onSelected: (value) => setState(() => _lowOnly = value),
                  selectedColor: const Color(0xffe5f2ef),
                  checkmarkColor: green,
                ),
              ),
            ],
          ),
        ),
        if (categories.isNotEmpty || uncategorised > 0)
          SingleChildScrollView(
            key: const ValueKey('category-filter'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Row(
              children: [
                _CategoryChip(
                  label: l10n.inventoryAllCategories,
                  count: widget.state.products.length,
                  selected: selected == null,
                  onTap: () => setState(() => _categoryId = null),
                ),
                for (final category in categories)
                  _CategoryChip(
                    label: '${category['name']}',
                    count: counts['${category['id']}'] ?? 0,
                    selected: selected == '${category['id']}',
                    onTap: () =>
                        setState(() => _categoryId = '${category['id']}'),
                  ),
                if (uncategorised > 0)
                  _CategoryChip(
                    label: l10n.inventoryUncategorised,
                    count: uncategorised,
                    selected: selected == '',
                    onTap: () => setState(() => _categoryId = ''),
                  ),
              ],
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
                        title: _search.text.isEmpty && selected == null
                            ? l10n.inventoryEmptyTitle
                            : l10n.inventoryNothingFound,
                        message: _search.text.isNotEmpty
                            ? l10n.inventoryNothingFoundMessage
                            : selected != null
                            ? l10n.inventoryCategoryEmptyMessage
                            : isOwner
                            ? l10n.inventoryEmptyOwnerMessage
                            : l10n.inventoryEmptyStaffMessage,
                        icon: Icons.inventory_2_outlined,
                      ),
                      if (_search.text.trim().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: OutlinedButton.icon(
                            onPressed: () => showRequestedItemDialog(
                              context,
                              widget.state,
                              initialName: _search.text.trim(),
                            ),
                            icon: const Icon(Icons.playlist_add_rounded),
                            label: Text(
                              l10n.inventoryAddToRequested(
                                _search.text.trim(),
                              ),
                            ),
                          ),
                        ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 26),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 9),
                    itemBuilder: (context, index) => _ProductTile(
                      api: widget.state.api,
                      product: Map<String, dynamic>.from(
                        filtered[index] as Map,
                      ),
                      onTap: () => _showProductDetails(
                        context,
                        Map<String, dynamic>.from(filtered[index] as Map),
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Future<void> _showProductForm(BuildContext context) =>
      showProductFormSheet(context, widget.state);

  Future<void> _showProductDetails(
    BuildContext context,
    Map<String, dynamic> product,
  ) async {
    final l10n = context.l10n;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _SheetFrame(
        title: '${product['name']}',
        subtitle: l10n.inventorySkuLabel('${product['sku']}'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (product['imageFile'] != null) ...[
              Center(
                child: ProductPhoto(
                  api: widget.state.api,
                  product: product,
                  size: 180,
                  radius: 20,
                ),
              ),
              const SizedBox(height: 14),
            ],
            SurfaceCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: _DetailStat(
                      label: l10n.inventoryOnHand,
                      value: '${product['quantity']}',
                      icon: Icons.inventory_2_outlined,
                    ),
                  ),
                  Expanded(
                    child: _DetailStat(
                      label: l10n.inventorySellPrice,
                      value: money(product['sellingPrice']),
                      icon: Icons.sell_outlined,
                    ),
                  ),
                  if (widget.state.isOwner)
                    Expanded(
                      child: _DetailStat(
                        label: l10n.inventoryCost,
                        value: money(product['costPrice']),
                        icon: Icons.payments_outlined,
                      ),
                    )
                  else
                    Expanded(
                      child: _DetailStat(
                        label: l10n.inventoryReorderAt,
                        value: '${product['reorderLevel'] ?? 0}',
                        icon: Icons.notifications_none_rounded,
                      ),
                    ),
                ],
              ),
            ),
            if (stockSince(product) case final since?) ...[
              const SizedBox(height: 12),
              Row(
                key: const ValueKey('product-in-shop'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.schedule_rounded, size: 18, color: green),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${product['lastPurchasedAt'] != null ? l10n.inventoryLastReceived(dayLabel(since)) : l10n.inventoryAddedOn(dayLabel(since))} · ${l10n.inventoryInShop(daysInShop(since))}',
                      style: const TextStyle(color: ink, fontSize: 13.5),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            Text(
              l10n.inventoryCategoryLine(
                '${(product['category'] as Map?)?['name'] ?? l10n.inventoryUncategorised}',
              ),
              style: const TextStyle(color: muted),
            ),
            if (!widget.state.isOwner) ...[
              const SizedBox(height: 12),
              Text(
                asNum(product['quantity']) <= asNum(product['reorderLevel'])
                    ? l10n.inventoryRunningLow
                    : l10n.inventoryInStock,
                style: const TextStyle(color: muted, fontSize: 13),
              ),
            ],
            if (widget.state.isOwner) ...[
              const SizedBox(height: 17),
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: l10n.inventoryEditProduct,
                      icon: Icons.edit_outlined,
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _showEditProduct(context, product);
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PrimaryButton(
                      label: l10n.inventoryAdjustStock,
                      icon: Icons.tune_rounded,
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _showAdjustment(context, product);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  TextButton.icon(
                    onPressed: () async {
                      try {
                        final rows =
                            await widget.state.api.get(
                                  '/products/${product['id']}/movements',
                                )
                                as List;
                        if (context.mounted) {
                          Navigator.pop(sheetContext);
                          _showMovements(context, product, rows);
                        }
                      } catch (e) {
                        if (context.mounted) {
                          showMessage(context, e.toString(), error: true);
                        }
                      }
                    },
                    icon: const Icon(Icons.history_rounded),
                    label: Text(l10n.inventoryViewHistory),
                  ),
                  TextButton.icon(
                    onPressed: _printing
                        ? null
                        : () {
                            Navigator.pop(sheetContext);
                            _requestPrintLabels(context, ['${product['id']}']);
                          },
                    icon: const Icon(Icons.print_outlined),
                    label: Text(l10n.inventoryPrintOneLabel),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showEditProduct(
    BuildContext context,
    Map<String, dynamic> product,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ProductFormSheet(
        state: widget.state,
        parentContext: context,
        product: product,
      ),
    );
  }

  Future<void> _showAdjustment(
    BuildContext context,
    Map<String, dynamic> product,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AdjustmentSheet(
        state: widget.state,
        parentContext: context,
        product: product,
      ),
    );
  }

  void _showMovements(
    BuildContext context,
    Map<String, dynamic> product,
    List<dynamic> rows,
  ) {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SheetFrame(
        title: l10n.inventoryHistoryTitle,
        subtitle: l10n.inventoryHistorySubtitle(
          '${product['name']}',
          rows.length,
        ),
        child: rows.isEmpty
            ? EmptyState(
                title: l10n.inventoryNoMovements,
                message: l10n.inventoryNoMovementsMessage,
              )
            : Column(
                children: rows.take(25).map((raw) {
                  final item = raw as Map;
                  final qty = asNum(item['quantity']);
                  final incoming = qty > 0 || item['movementType'] == 'IN';
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: incoming
                          ? const Color(0xffe7f3eb)
                          : const Color(0xffffeee8),
                      child: Icon(
                        incoming
                            ? Icons.south_west_rounded
                            : Icons.north_east_rounded,
                        size: 17,
                        color: incoming ? green : const Color(0xffbd594e),
                      ),
                    ),
                    title: Text(
                      _movementLabel(l10n, item),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: ink,
                      ),
                    ),
                    subtitle: Text(
                      dateLabel(item['createdAt']),
                      style: const TextStyle(color: muted, fontSize: 11),
                    ),
                    trailing: Text(
                      '${incoming ? '+' : ''}$qty',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: incoming ? green : ink,
                      ),
                    ),
                  );
                }).toList(),
              ),
      ),
    );
  }
}

/// The id of a product's category, or '' when it has none.
@visibleForTesting
String productCategoryId(Map product) =>
    '${product['categoryId'] ?? (product['category'] as Map?)?['id'] ?? ''}';

/// A category filter chip with its number of products.
class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        label: '$label, ${context.l10n.inventoryProductCount(count)}',
        excludeSemantics: true,
        selected: selected,
        button: true,
        child: ChoiceChip(
          selected: selected,
          showCheckmark: false,
          onSelected: (_) => onTap(),
          selectedColor: const Color(0xffe5f2ef),
          side: BorderSide(color: selected ? green : const Color(0xffdfe5e3)),
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 160),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? green : ink,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                decoration: BoxDecoration(
                  color: selected ? green : const Color(0xffeef1f0),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The server stores fixed English reasons for automatic movements; show those
/// in the app's language. Reasons typed by the owner are shown as written.
String _movementLabel(AppLocalizations l10n, Map item) {
  final reason = item['reason'];
  if (reason is String) {
    if (reason == 'Opening stock') return l10n.inventoryOpeningStock;
    if (reason == 'Sale') return l10n.inventoryReasonSale;
    if (reason == 'Purchase received') return l10n.inventoryReasonPurchase;
    if (reason.startsWith('Void ')) {
      return l10n.inventoryReasonVoid(reason.substring(5));
    }
    return reason;
  }
  return switch (item['movementType']) {
    'IN' => l10n.inventoryMovementIn,
    'OUT' => l10n.inventoryMovementOut,
    'ADJUSTMENT' => l10n.inventoryMovementAdjustment,
    final type => '$type',
  };
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({
    required this.api,
    required this.product,
    required this.onTap,
  });
  final ApiClient api;
  final Map<String, dynamic> product;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final quantity = asNum(product['quantity']);
    final reorder = asNum(product['reorderLevel']);
    final low = quantity <= reorder;
    final since = stockSince(product);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(19),
      child: SurfaceCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            ProductPhoto(api: api, product: product),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${product['name']}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${product['sku']}  ·  ${((product['category'] as Map?)?['name']) ?? context.l10n.inventoryNoCategory}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: muted, fontSize: 11),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    money(product['sellingPrice']),
                    style: const TextStyle(
                      color: green,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  if (since != null && quantity > 0) ...[
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 12,
                          color: muted,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            context.l10n.inventoryInShop(daysInShop(since)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: muted, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 9),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$quantity',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: ink,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: low
                        ? const Color(0xfffff0e2)
                        : const Color(0xffeaf3ed),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    low
                        ? context.l10n.inventoryBadgeLow
                        : context.l10n.inventoryBadgeInStock,
                    style: TextStyle(
                      fontSize: 9,
                      letterSpacing: .3,
                      fontWeight: FontWeight.w800,
                      color: low ? const Color(0xffaa641e) : green,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.child, this.subtitle});
  final String title;
  final String? subtitle;
  final Widget child;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .9,
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Color(0xfff7f8f7),
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            21,
            13,
            21,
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
              const SizedBox(height: 19),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  color: ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 5),
                Text(
                  subtitle!,
                  style: const TextStyle(color: muted, fontSize: 13),
                ),
              ],
              const SizedBox(height: 17),
              child,
            ],
          ),
        ),
      ),
    ),
  );
}

class _DetailStat extends StatelessWidget {
  const _DetailStat({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label, value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Icon(icon, color: green, size: 19),
      const SizedBox(height: 6),
      Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: ink,
          fontWeight: FontWeight.w800,
          fontSize: 13,
        ),
      ),
      const SizedBox(height: 3),
      Text(label, style: const TextStyle(color: muted, fontSize: 10)),
    ],
  );
}

String? _required(String? value) => (value ?? '').trim().isEmpty
    ? KooLocalizations.current.inventoryRequired
    : null;
String? _amount(String? value) =>
    double.tryParse(value ?? '') == null || double.parse(value!) < 0
    ? KooLocalizations.current.inventoryInvalidAmount
    : null;
String? _whole(String? value) =>
    int.tryParse(value ?? '') == null || int.parse(value!) < 0
    ? KooLocalizations.current.inventoryWholeNumber
    : null;

class _ProductFormSheet extends StatefulWidget {
  const _ProductFormSheet({
    required this.state,
    required this.parentContext,
    this.product,
    this.initialName,
    this.requestedItemId,
  });
  final AppState state;
  final BuildContext parentContext;
  final Map<String, dynamic>? product;
  final String? initialName;
  final String? requestedItemId;
  @override
  State<_ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<_ProductFormSheet> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _sku;
  late final TextEditingController _cost;
  late final TextEditingController _price;
  late final TextEditingController _opening;
  late final TextEditingController _reorder;
  late String _categoryId;
  File? _photo; // newly picked photo, already resized/compressed by the picker
  bool _removePhoto = false;

  bool get _isEdit => widget.product != null;
  bool get _hasExistingPhoto =>
      !_removePhoto && widget.product?['imageFile'] != null;

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      // Shrink on the phone first to save mobile data; the server re-compresses to WebP.
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 75,
      );
      if (picked != null && mounted) {
        setState(() {
          _photo = File(picked.path);
          _removePhoto = false;
        });
      }
    } catch (error) {
      if (mounted) {
        final message = source == ImageSource.camera
            ? context.l10n.inventoryPhotoCameraError('$error')
            : context.l10n.inventoryPhotoGalleryError('$error');
        showMessage(context, message, error: true);
      }
    }
  }

  Widget _photoPicker() {
    const size = 72.0;
    final Widget preview = _photo != null
        ? ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.file(
              _photo!,
              width: size,
              height: size,
              fit: BoxFit.cover,
            ),
          )
        : _hasExistingPhoto
        ? ProductPhoto(
            api: widget.state.api,
            product: widget.product!,
            size: size,
            radius: 16,
          )
        : Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: const Color(0xffeaf3f1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.add_a_photo_outlined, color: green),
          );
    final hasPhoto = _photo != null || _hasExistingPhoto;
    return Row(
      children: [
        preview,
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.inventoryPhotoOptional,
                style: const TextStyle(color: ink, fontWeight: FontWeight.w600),
              ),
              Wrap(
                spacing: 4,
                children: [
                  TextButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera_outlined, size: 18),
                    label: Text(context.l10n.inventoryPhotoTake),
                  ),
                  TextButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: Text(context.l10n.inventoryPhotoGallery),
                  ),
                  if (hasPhoto)
                    TextButton(
                      onPressed: () => setState(() {
                        _photo = null;
                        _removePhoto = _isEdit;
                      }),
                      child: Text(context.l10n.remove),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _name = TextEditingController(
      text: product?['name']?.toString() ?? widget.initialName ?? '',
    );
    _sku = TextEditingController(text: product?['sku']?.toString() ?? '');
    _cost = TextEditingController(text: '${product?['costPrice'] ?? 0}');
    _price = TextEditingController(text: '${product?['sellingPrice'] ?? 0}');
    _opening = TextEditingController(text: '0');
    _reorder = TextEditingController(text: '${product?['reorderLevel'] ?? 0}');
    final categoryIds = widget.state.categories
        .map((raw) => '${(raw as Map)['id']}')
        .toList();
    final currentCategory = '${product?['categoryId'] ?? ''}';
    _categoryId = categoryIds.contains(currentCategory)
        ? currentCategory
        : (categoryIds.isNotEmpty ? categoryIds.first : '');
  }

  @override
  void dispose() {
    for (final controller in [_name, _sku, _cost, _price, _opening, _reorder]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _SheetFrame(
    title: _isEdit
        ? context.l10n.inventoryEditProduct
        : context.l10n.inventoryAddAProduct,
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _photoPicker(),
          const SizedBox(height: 14),
          TextFormField(
            controller: _name,
            decoration: InputDecoration(
              labelText: context.l10n.inventoryProductName,
            ),
            validator: _required,
          ),
          const SizedBox(height: 11),
          TextFormField(
            controller: _sku,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: context.l10n.inventorySkuField,
            ),
            validator: _required,
          ),
          const SizedBox(height: 11),
          DropdownButtonFormField<String>(
            initialValue: _categoryId,
            decoration: InputDecoration(
              labelText: context.l10n.inventoryCategory,
            ),
            items: widget.state.categories.map((raw) {
              final category = raw as Map;
              return DropdownMenuItem(
                value: '${category['id']}',
                child: Text('${category['name']}'),
              );
            }).toList(),
            onChanged: (value) => setState(() => _categoryId = value!),
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _cost,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: context.l10n.inventoryCostPrice,
                  ),
                  validator: _amount,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: context.l10n.inventorySellingPrice,
                  ),
                  validator: _amount,
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          if (_isEdit)
            TextFormField(
              controller: _reorder,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: context.l10n.inventoryLowStockAlert,
              ),
              validator: _whole,
            )
          else
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _opening,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: context.l10n.inventoryOpeningStock,
                    ),
                    validator: _whole,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _reorder,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: context.l10n.inventoryLowStockAlert,
                    ),
                    validator: _whole,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 19),
          PrimaryButton(
            label: _isEdit
                ? context.l10n.inventorySaveChanges
                : context.l10n.inventorySaveProduct,
            icon: Icons.check_rounded,
            onPressed: () async {
              if (!_form.currentState!.validate()) return;
              final l10n = context.l10n;
              final payload = <String, dynamic>{
                'name': _name.text.trim(),
                'sku': _sku.text.trim(),
                'categoryId': _categoryId,
                'costPrice': double.parse(_cost.text),
                'sellingPrice': double.parse(_price.text),
                if (!_isEdit) 'quantity': int.parse(_opening.text),
                if (!_isEdit && widget.requestedItemId != null)
                  'requestedItemId': widget.requestedItemId,
                'reorderLevel': int.parse(_reorder.text),
              };
              final photo = _photo;
              final removePhoto = _removePhoto;
              final isEdit = _isEdit;
              final api = widget.state.api;
              final parentContext = widget.parentContext;
              String? photoError;
              FocusScope.of(context).unfocus();
              Navigator.pop(context);
              await performAction(
                parentContext,
                widget.state,
                () async {
                  final String productId;
                  if (isEdit) {
                    productId = '${widget.product!['id']}';
                    await api.patch('/products/$productId', payload);
                  } else {
                    final created = await api.post('/products', payload) as Map;
                    productId = '${created['id']}';
                  }
                  // The product is saved even if the photo step fails.
                  try {
                    if (photo != null) {
                      await api.uploadFile(
                        '/products/$productId/image',
                        field: 'image',
                        file: photo,
                      );
                    } else if (removePhoto) {
                      await api.delete('/products/$productId/image');
                    }
                  } on ApiException catch (error) {
                    photoError = error.message;
                  }
                  await widget.state.refresh();
                },
                success: isEdit
                    ? l10n.inventoryProductUpdated
                    : l10n.inventoryProductAdded,
              );
              if (photoError != null && parentContext.mounted) {
                showMessage(
                  parentContext,
                  parentContext.l10n.inventoryPhotoNotSaved(photoError!),
                  error: true,
                );
              }
            },
          ),
        ],
      ),
    ),
  );
}

class _AdjustmentSheet extends StatefulWidget {
  const _AdjustmentSheet({
    required this.state,
    required this.parentContext,
    required this.product,
  });
  final AppState state;
  final BuildContext parentContext;
  final Map<String, dynamic> product;
  @override
  State<_AdjustmentSheet> createState() => _AdjustmentSheetState();
}

class _AdjustmentSheetState extends State<_AdjustmentSheet> {
  final _count = TextEditingController();
  final _reason = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _add = true;

  @override
  void dispose() {
    _count.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _SheetFrame(
    title: context.l10n.inventoryAdjustStock,
    subtitle: context.l10n.inventoryAdjustSubtitle(
      '${widget.product['name']}',
      '${widget.product['quantity']}',
    ),
    child: Form(
      key: _form,
      child: Column(
        children: [
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(
                value: true,
                label: Text(context.l10n.inventoryAddStock),
                icon: const Icon(Icons.add_rounded),
              ),
              ButtonSegment(
                value: false,
                label: Text(context.l10n.remove),
                icon: const Icon(Icons.remove_rounded),
              ),
            ],
            selected: {_add},
            onSelectionChanged: (value) => setState(() => _add = value.first),
          ),
          const SizedBox(height: 13),
          TextFormField(
            controller: _count,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: context.l10n.inventoryQuantity,
            ),
            validator: _whole,
          ),
          const SizedBox(height: 11),
          TextFormField(
            controller: _reason,
            decoration: InputDecoration(
              labelText: context.l10n.inventoryReason,
            ),
            validator: _required,
          ),
          const SizedBox(height: 19),
          PrimaryButton(
            label: context.l10n.inventorySaveAdjustment,
            icon: Icons.check_rounded,
            onPressed: () async {
              if (!_form.currentState!.validate()) return;
              final l10n = context.l10n;
              final value = int.parse(_count.text) * (_add ? 1 : -1);
              final reasonText = _reason.text.trim();
              FocusScope.of(context).unfocus();
              Navigator.pop(context);
              await performAction(widget.parentContext, widget.state, () async {
                await widget.state.api.post('/stock/adjustments', {
                  'productId': widget.product['id'],
                  'change': value,
                  'reason': reasonText,
                });
                await widget.state.refresh();
              }, success: l10n.inventoryStockUpdated);
            },
          ),
        ],
      ),
    ),
  );
}

class _PrintLabelsDialog extends StatefulWidget {
  const _PrintLabelsDialog({required this.count});
  final int count;

  @override
  State<_PrintLabelsDialog> createState() => _PrintLabelsDialogState();
}

class _PrintLabelsDialogState extends State<_PrintLabelsDialog> {
  bool _includePrice = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.inventoryPrintDialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.inventoryPrintDialogMessage(widget.count),
            style: const TextStyle(color: muted, fontSize: 13.5),
          ),
          const SizedBox(height: 12),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.inventoryIncludePrice),
            subtitle: Text(
              l10n.inventoryIncludePriceHint,
              style: const TextStyle(fontSize: 12),
            ),
            value: _includePrice,
            onChanged: (value) => setState(() => _includePrice = value),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton.icon(
          onPressed: () => Navigator.pop(context, _includePrice),
          icon: const Icon(Icons.print_outlined, size: 18),
          label: Text(l10n.inventoryPrintAction),
        ),
      ],
    );
  }
}
