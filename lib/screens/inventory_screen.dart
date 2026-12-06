import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../widgets/common.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key, required this.state});
  final AppState state;
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final _search = TextEditingController();
  bool _lowOnly = false;
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.state.products.where((raw) {
      final item = raw as Map;
      final query = _search.text.trim().toLowerCase();
      final matches =
          query.isEmpty ||
          '${item['name']} ${item['sku']}'.toLowerCase().contains(query);
      final low = asNum(item['quantity']) <= asNum(item['reorderLevel']);
      return matches && (!_lowOnly || low);
    }).toList();
    final lowCount = widget.state.products.where((raw) {
      final item = raw as Map;
      return asNum(item['quantity']) <= asNum(item['reorderLevel']);
    }).length;
    return Column(
      children: [
        PageHeader(
          title: 'Inventory',
          subtitle:
              '${widget.state.products.length} products · $lowCount need attention',
          action: IconButton.filledTonal(
            onPressed: () => _showProductForm(context),
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Add product',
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
                  decoration: const InputDecoration(
                    hintText: 'Search name or SKU',
                    prefixIcon: Icon(Icons.search_rounded),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              FilterChip(
                selected: _lowOnly,
                label: const Text('Low stock'),
                onSelected: (value) => setState(() => _lowOnly = value),
                selectedColor: const Color(0xffe5f2ef),
                checkmarkColor: green,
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
                        title: _search.text.isEmpty
                            ? 'No products yet'
                            : 'Nothing found',
                        message: _search.text.isEmpty
                            ? 'Add your products to start keeping track.'
                            : 'Try another name or SKU.',
                        icon: Icons.inventory_2_outlined,
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 26),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 9),
                    itemBuilder: (context, index) => _ProductTile(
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

  Future<void> _showProductForm(BuildContext context) async {
    if (widget.state.categories.isEmpty) {
      showMessage(
        context,
        'Add a category first in More → Categories',
        error: true,
      );
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _ProductFormSheet(state: widget.state, parentContext: context),
    );
  }

  Future<void> _showProductDetails(
    BuildContext context,
    Map<String, dynamic> product,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _SheetFrame(
        title: '${product['name']}',
        subtitle: 'SKU ${product['sku']}',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SurfaceCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: _DetailStat(
                      label: 'On hand',
                      value: '${product['quantity']}',
                      icon: Icons.inventory_2_outlined,
                    ),
                  ),
                  Expanded(
                    child: _DetailStat(
                      label: 'Sell price',
                      value: money(product['sellingPrice']),
                      icon: Icons.sell_outlined,
                    ),
                  ),
                  Expanded(
                    child: _DetailStat(
                      label: 'Cost',
                      value: money(product['costPrice']),
                      icon: Icons.payments_outlined,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Category · ${(product['category'] as Map?)?['name'] ?? 'Uncategorised'}',
              style: const TextStyle(color: muted),
            ),
            const SizedBox(height: 17),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: 'Edit product',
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
                    label: 'Adjust stock',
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
              label: const Text('View stock history'),
            ),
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
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SheetFrame(
        title: 'Stock history',
        subtitle: '${product['name']} · ${rows.length} recent movements',
        child: rows.isEmpty
            ? const EmptyState(
                title: 'No movements',
                message: 'Stock activity will appear here.',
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
                      item['reason'] ?? '${item['movementType']}',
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

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product, required this.onTap});
  final Map<String, dynamic> product;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final quantity = asNum(product['quantity']);
    final reorder = asNum(product['reorderLevel']);
    final low = quantity <= reorder;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(19),
      child: SurfaceCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xffeaf3f1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(Icons.inventory_2_outlined, color: green),
            ),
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
                    '${product['sku']}  ·  ${((product['category'] as Map?)?['name']) ?? 'No category'}',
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
                    low ? 'LOW' : 'IN STOCK',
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

String? _required(String? value) =>
    (value ?? '').trim().isEmpty ? 'Required' : null;
String? _amount(String? value) =>
    double.tryParse(value ?? '') == null || double.parse(value!) < 0
    ? 'Enter a valid amount'
    : null;
String? _whole(String? value) =>
    int.tryParse(value ?? '') == null || int.parse(value!) < 0
    ? 'Use a whole number'
    : null;

class _ProductFormSheet extends StatefulWidget {
  const _ProductFormSheet({
    required this.state,
    required this.parentContext,
    this.product,
  });
  final AppState state;
  final BuildContext parentContext;
  final Map<String, dynamic>? product;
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

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _name = TextEditingController(text: product?['name']?.toString() ?? '');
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
    title: _isEdit ? 'Edit product' : 'Add a product',
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Product name'),
            validator: _required,
          ),
          const SizedBox(height: 11),
          TextFormField(
            controller: _sku,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(labelText: 'SKU / item code'),
            validator: _required,
          ),
          const SizedBox(height: 11),
          DropdownButtonFormField<String>(
            initialValue: _categoryId,
            decoration: const InputDecoration(labelText: 'Category'),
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
                  decoration: const InputDecoration(labelText: 'Cost price'),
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
                  decoration: const InputDecoration(labelText: 'Selling price'),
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
              decoration: const InputDecoration(
                labelText: 'Low stock alert at',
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
                    decoration: const InputDecoration(
                      labelText: 'Opening stock',
                    ),
                    validator: _whole,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _reorder,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Low stock alert at',
                    ),
                    validator: _whole,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 19),
          PrimaryButton(
            label: _isEdit ? 'Save changes' : 'Save product',
            icon: Icons.check_rounded,
            onPressed: () async {
              if (!_form.currentState!.validate()) return;
              final payload = <String, dynamic>{
                'name': _name.text.trim(),
                'sku': _sku.text.trim(),
                'categoryId': _categoryId,
                'costPrice': double.parse(_cost.text),
                'sellingPrice': double.parse(_price.text),
                if (!_isEdit) 'quantity': int.parse(_opening.text),
                'reorderLevel': int.parse(_reorder.text),
              };
              FocusScope.of(context).unfocus();
              Navigator.pop(context);
              await performAction(widget.parentContext, widget.state, () async {
                if (_isEdit) {
                  await widget.state.api.patch(
                    '/products/${widget.product!['id']}',
                    payload,
                  );
                } else {
                  await widget.state.api.post('/products', payload);
                }
                await widget.state.refresh();
              }, success: _isEdit ? 'Product updated' : 'Product added');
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
    title: 'Adjust stock',
    subtitle:
        '${widget.product['name']} · ${widget.product['quantity']} on hand',
    child: Form(
      key: _form,
      child: Column(
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: true,
                label: Text('Add stock'),
                icon: Icon(Icons.add_rounded),
              ),
              ButtonSegment(
                value: false,
                label: Text('Remove'),
                icon: Icon(Icons.remove_rounded),
              ),
            ],
            selected: {_add},
            onSelectionChanged: (value) => setState(() => _add = value.first),
          ),
          const SizedBox(height: 13),
          TextFormField(
            controller: _count,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Quantity'),
            validator: _whole,
          ),
          const SizedBox(height: 11),
          TextFormField(
            controller: _reason,
            decoration: const InputDecoration(labelText: 'Reason'),
            validator: _required,
          ),
          const SizedBox(height: 19),
          PrimaryButton(
            label: 'Save adjustment',
            icon: Icons.check_rounded,
            onPressed: () async {
              if (!_form.currentState!.validate()) return;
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
              }, success: 'Stock updated');
            },
          ),
        ],
      ),
    ),
  );
}
