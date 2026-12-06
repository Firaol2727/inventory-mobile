import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/api_client.dart';
import '../widgets/product_photo.dart';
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
    final isOwner = widget.state.isOwner;
    return Column(
      children: [
        PageHeader(
          title: isOwner ? 'Inventory' : 'Stock',
          subtitle:
              '${widget.state.products.length} products · $lowCount need attention',
          // Sales staff can look up stock but only the owner changes it.
          action: isOwner
              ? IconButton.filledTonal(
                  onPressed: () => _showProductForm(context),
                  icon: const Icon(Icons.add_rounded),
                  tooltip: 'Add product',
                )
              : null,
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
                        message: _search.text.isNotEmpty
                            ? 'Try another name or SKU.'
                            : isOwner
                            ? 'Add your products to start keeping track.'
                            : 'The shop owner has not added products yet.',
                        icon: Icons.inventory_2_outlined,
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
                  if (widget.state.isOwner)
                    Expanded(
                      child: _DetailStat(
                        label: 'Cost',
                        value: money(product['costPrice']),
                        icon: Icons.payments_outlined,
                      ),
                    )
                  else
                    Expanded(
                      child: _DetailStat(
                        label: 'Reorder at',
                        value: '${product['reorderLevel'] ?? 0}',
                        icon: Icons.notifications_none_rounded,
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
            if (!widget.state.isOwner) ...[
              const SizedBox(height: 12),
              Text(
                asNum(product['quantity']) <= asNum(product['reorderLevel'])
                    ? 'Running low. Let the shop owner know so it can be restocked.'
                    : 'In stock.',
                style: const TextStyle(color: muted, fontSize: 13),
              ),
            ],
            if (widget.state.isOwner) ...[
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
        final where = source == ImageSource.camera ? 'camera' : 'photo library';
        showMessage(context, 'Could not open the $where: $error', error: true);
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
              const Text(
                'Photo (optional)',
                style: TextStyle(color: ink, fontWeight: FontWeight.w600),
              ),
              Wrap(
                spacing: 4,
                children: [
                  TextButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera_outlined, size: 18),
                    label: const Text('Camera'),
                  ),
                  TextButton.icon(
                    onPressed: () => _pickPhoto(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: const Text('Gallery'),
                  ),
                  if (hasPhoto)
                    TextButton(
                      onPressed: () => setState(() {
                        _photo = null;
                        _removePhoto = _isEdit;
                      }),
                      child: const Text('Remove'),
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
          _photoPicker(),
          const SizedBox(height: 14),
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
              final photo = _photo;
              final removePhoto = _removePhoto;
              final isEdit = _isEdit;
              final api = widget.state.api;
              final parentContext = widget.parentContext;
              String? photoError;
              FocusScope.of(context).unfocus();
              Navigator.pop(context);
              await performAction(parentContext, widget.state, () async {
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
              }, success: isEdit ? 'Product updated' : 'Product added');
              if (photoError != null && parentContext.mounted) {
                showMessage(
                  parentContext,
                  'The product was saved, but its photo was not: $photoError',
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
