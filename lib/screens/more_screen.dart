import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../core/identity.dart';
import '../widgets/common.dart';
import 'app_lock_screen.dart';
import 'contact_screen.dart';
import 'shops_screen.dart';
import 'staff_performance_screen.dart';
import 'subscription_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key, required this.state});
  final AppState state;
  @override
  Widget build(BuildContext context) {
    if (!state.isOwner) {
      return CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: PageHeader(title: 'Account', subtitle: 'Sales staff access'),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _AccountCard(
                  title: 'Sales staff',
                  label: state.accountLabel ?? '',
                  onSignOut: state.signOut,
                ),
                const SizedBox(height: 12),
                _ShopsTile(state: state),
                const SizedBox(height: 8),
                _ContactTile(state: state),
                const SizedBox(height: 8),
                _AppLockTile(state: state),
              ]),
            ),
          ),
        ],
      );
    }
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: PageHeader(
            title: 'More',
            subtitle: 'Stock in, costs, and settings',
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _AccountCard(
                title: 'Shop owner',
                label: state.accountLabel ?? '',
                onSignOut: state.signOut,
              ),
              const SizedBox(height: 16),
              _SubscriptionCard(
                subscription: state.subscription,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SubscriptionScreen(state: state),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _ShopsTile(state: state),
              const SizedBox(height: 8),
              _ContactTile(state: state),
              const SizedBox(height: 8),
              _AppLockTile(state: state),
              const SizedBox(height: 18),
              const SectionTitle('Shop operations'),
              const SizedBox(height: 11),
              _OperationTile(
                icon: Icons.local_shipping_outlined,
                title: 'Receive a purchase',
                subtitle: 'Add delivered items into stock',
                tint: const Color(0xfffff0dc),
                onTap: () => _showPurchase(context),
              ),
              const SizedBox(height: 8),
              _OperationTile(
                icon: Icons.receipt_outlined,
                title: 'Record an expense',
                subtitle: 'Rent, transport, utilities and more',
                tint: const Color(0xfff2eafa),
                onTap: () => _showExpense(context),
              ),
              const SizedBox(height: 8),
              _OperationTile(
                icon: Icons.sell_outlined,
                title: 'Manage categories',
                subtitle: '${state.categories.length} product categories',
                tint: const Color(0xffe7eef8),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CategoryManager(state: state),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _OperationTile(
                icon: Icons.badge_outlined,
                title: 'Sales staff access',
                subtitle: 'Add staff who can record sales and view reports',
                tint: const Color(0xffe7f3eb),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SalesStaffManager(state: state),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _OperationTile(
                icon: Icons.leaderboard_outlined,
                title: 'Staff performance',
                subtitle: 'Sales and profit by person, today to this month',
                tint: const Color(0xffe5f2ef),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StaffPerformanceScreen(state: state),
                  ),
                ),
              ),
              const SizedBox(height: 23),
              const SectionTitle('Recent purchases'),
              const SizedBox(height: 10),
              if (state.purchases.isEmpty)
                const SurfaceCard(
                  padding: EdgeInsets.all(4),
                  child: EmptyState(
                    title: 'No purchases yet',
                    message: 'Received stock will appear here.',
                    icon: Icons.local_shipping_outlined,
                  ),
                )
              else
                ...state.purchases.take(4).map((raw) {
                  final p = raw as Map;
                  final items = p['items'] as List? ?? [];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SurfaceCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xfffff1df),
                            child: Icon(
                              Icons.inventory_2_outlined,
                              color: Color(0xffac6a1b),
                              size: 19,
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${p['supplier'] ?? p['referenceNumber']}',
                                  style: const TextStyle(
                                    color: ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${items.length} products · ${dateLabel(p['createdAt'])}',
                                  style: const TextStyle(
                                    color: muted,
                                    fontSize: 11,
                                  ),
                                ),
                                if ('${p['notes'] ?? ''}'.trim().isNotEmpty)
                                  Text(
                                    '${p['notes']}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: muted,
                                      fontSize: 11,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Text(
                            money(p['totalAmount']),
                            style: const TextStyle(
                              color: ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 19),
              const SectionTitle('Recent expenses'),
              const SizedBox(height: 10),
              if (state.expenses.isEmpty)
                const SurfaceCard(
                  padding: EdgeInsets.all(4),
                  child: EmptyState(
                    title: 'No expenses yet',
                    message: 'Record shop running costs to track net profit.',
                    icon: Icons.payments_outlined,
                  ),
                )
              else
                ...state.expenses.take(4).map((raw) {
                  final item = raw as Map;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SurfaceCard(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xfff2eafa),
                            child: Icon(
                              Icons.receipt_outlined,
                              color: Color(0xff7655a3),
                              size: 19,
                            ),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${item['description']}',
                                  style: const TextStyle(
                                    color: ink,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${item['category'] ?? 'General'} · ${dateLabel(item['createdAt'])}',
                                  style: const TextStyle(
                                    color: muted,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '− ${money(item['amount'])}',
                            style: const TextStyle(
                              color: Color(0xffad574c),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ]),
          ),
        ),
      ],
    );
  }

  Future<void> _showExpense(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ExpenseFormSheet(state: state, parentContext: context),
    );
  }

  Future<void> _showPurchase(BuildContext context) async {
    if (state.products.isEmpty) {
      showMessage(context, 'Add products before receiving stock.', error: true);
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) =>
          _PurchaseForm(state: state, parentContext: context),
    );
  }
}

class _PurchaseForm extends StatefulWidget {
  const _PurchaseForm({required this.state, required this.parentContext});
  final AppState state;
  final BuildContext parentContext;
  @override
  State<_PurchaseForm> createState() => _PurchaseFormState();
}

class _PurchaseFormState extends State<_PurchaseForm> {
  final _supplier = TextEditingController();
  final _notes = TextEditingController();
  final Map<String, int> _counts = {};
  final Map<String, TextEditingController> _costs = {};

  @override
  void dispose() {
    _supplier.dispose();
    _notes.dispose();
    for (final controller in _costs.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _costFor(Map product) => _costs.putIfAbsent(
    '${product['id']}',
    () => TextEditingController(
      text: asDouble(product['costPrice']).toStringAsFixed(2),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final chosen = _counts.entries.where((entry) => entry.value > 0).toList();
    final total = chosen.fold<double>(0, (sum, entry) {
      final product =
          widget.state.products.firstWhere(
                (raw) => '${(raw as Map)['id']}' == entry.key,
              )
              as Map;
      return sum + (double.tryParse(_costFor(product).text) ?? 0) * entry.value;
    });
    return _FormSheet(
      title: 'Receive a purchase',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _supplier,
            decoration: const InputDecoration(labelText: 'Supplier (optional)'),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _notes,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Purchase description (optional)',
              hintText: 'Add details about this delivery or purchase',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Delivered items',
            style: TextStyle(color: ink, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 7),
          ...widget.state.products.map((raw) {
            final product = raw as Map;
            final id = '${product['id']}';
            final count = _counts[id] ?? 0;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${product['name']}',
                          style: const TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: count == 0
                            ? null
                            : () => setState(() => _counts[id] = count - 1),
                        icon: const Icon(Icons.remove_circle_outline_rounded),
                      ),
                      Text('$count'),
                      IconButton(
                        onPressed: () =>
                            setState(() => _counts[id] = count + 1),
                        icon: const Icon(
                          Icons.add_circle_rounded,
                          color: green,
                        ),
                      ),
                    ],
                  ),
                  if (count > 0)
                    TextField(
                      controller: _costFor(product),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Unit cost',
                        isDense: true,
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                ],
              ),
            );
          }),
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 7),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text('Purchase total', style: TextStyle(color: muted)),
                ),
                Text(
                  money(total),
                  style: const TextStyle(
                    color: green,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: 'Receive stock',
            icon: Icons.check_rounded,
            onPressed: chosen.isEmpty
                ? null
                : () async {
                    final items = chosen.map((entry) {
                      final product =
                          widget.state.products.firstWhere(
                                (raw) => '${(raw as Map)['id']}' == entry.key,
                              )
                              as Map;
                      return {
                        'productId': entry.key,
                        'quantity': entry.value,
                        'unitCost':
                            double.tryParse(_costFor(product).text) ?? -1,
                      };
                    }).toList();
                    if (items.any((item) => (item['unitCost'] as double) < 0)) {
                      showMessage(
                        widget.parentContext,
                        'Enter a valid cost for each selected item.',
                        error: true,
                      );
                      return;
                    }
                    final supplier = _supplier.text.trim();
                    final notes = _notes.text.trim();
                    FocusScope.of(context).unfocus();
                    Navigator.pop(context);
                    await performAction(
                      widget.parentContext,
                      widget.state,
                      () async {
                        await widget.state.api.post('/purchases', {
                          'supplier': supplier,
                          if (notes.isNotEmpty) 'notes': notes,
                          'items': items,
                        });
                        await widget.state.refresh();
                      },
                      success: 'Purchase received and stock updated',
                    );
                  },
          ),
        ],
      ),
    );
  }
}

class CategoryManager extends StatelessWidget {
  const CategoryManager({super.key, required this.state});
  final AppState state;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        'Categories',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      actions: [
        IconButton(
          onPressed: () => _add(context),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    body: state.categories.isEmpty
        ? const Center(
            child: EmptyState(
              title: 'No categories',
              message: 'Create a category to organise your products.',
              icon: Icons.category_outlined,
            ),
          )
        : ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: state.categories.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = Map<String, dynamic>.from(
                state.categories[index] as Map,
              );
              final desc = '${item['description'] ?? ''}'.trim();
              final subtitle = desc;
              return SurfaceCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 5,
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xffe9eef8),
                    child: Icon(
                      Icons.category_outlined,
                      color: Color(0xff54719a),
                      size: 19,
                    ),
                  ),
                  title: Text(
                    '${item['name']}',
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    subtitle.isEmpty ? 'Product category' : subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => _edit(context, item),
                        icon: const Icon(Icons.edit_outlined, size: 19),
                      ),
                      IconButton(
                        onPressed: () => _delete(context, item),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: Color(0xffac5149),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
  );

  Future<void> _add(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CategoryFormSheet(state: state, parentContext: context),
    );
  }

  Future<void> _edit(BuildContext context, Map<String, dynamic> item) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          _CategoryFormSheet(state: state, parentContext: context, item: item),
    );
  }

  Future<void> _delete(BuildContext context, Map<String, dynamic> item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete category?'),
        content: Text(
          'Delete ${item['name']}? Categories assigned to products cannot be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await performAction(context, state, () async {
      await state.api.delete('/categories/${item['id']}');
      await state.refresh();
    }, success: 'Category deleted');
  }
}

class SalesStaffManager extends StatefulWidget {
  const SalesStaffManager({super.key, required this.state});
  final AppState state;

  @override
  State<SalesStaffManager> createState() => _SalesStaffManagerState();
}

class _SalesStaffManagerState extends State<SalesStaffManager> {
  List<dynamic> _staff = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.state.api.get('/auth/sales-users') as List;
      if (mounted) setState(() => _staff = List<dynamic>.from(result));
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sales staff')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _add(context),
      icon: const Icon(Icons.person_add_alt_1_rounded),
      label: const Text('Add sales staff'),
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? Center(
            child: Text(_error!, style: const TextStyle(color: muted)),
          )
        : _staff.isEmpty
        ? const Center(
            child: EmptyState(
              title: 'No sales staff yet',
              message:
                  'Add a staff login for recording sales and viewing sales reports.',
              icon: Icons.badge_outlined,
            ),
          )
        : RefreshIndicator(
            onRefresh: _load,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 90),
              itemCount: _staff.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final user = _staff[index] as Map;
                return SurfaceCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 5,
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xffe5f2ef),
                      child: Icon(Icons.point_of_sale_rounded, color: green),
                    ),
                    title: Text(
                      accountLabel(user, fallback: 'Sales staff'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    subtitle: Text(
                      [
                        if ('${user['fullName'] ?? ''}'.trim().isNotEmpty)
                          contactLine(user),
                        'Sales access',
                      ].where((part) => part.isNotEmpty).join(' · '),
                    ),
                    trailing: IconButton(
                      onPressed: () => _delete(context, user),
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 20,
                        color: Color(0xffac5149),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
  );

  Future<void> _add(BuildContext context) async {
    final name = TextEditingController();
    final identifier = TextEditingController();
    final password = TextEditingController();
    final form = GlobalKey<FormState>();
    final details = await showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add sales staff'),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Full name (optional)',
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: identifier,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Phone or email',
                  hintText: '0911 223 344 or name@example.com',
                  helperText: 'They sign in with this',
                ),
                validator: validateIdentifier,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: password,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password for staff login',
                ),
                validator: (value) => (value?.length ?? 0) >= 10
                    ? null
                    : 'Use at least 10 characters',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!form.currentState!.validate()) return;
              Navigator.pop(dialogContext, {
                'identifier': identifier.text.trim(),
                'password': password.text,
                'fullName': name.text.trim(),
              });
            },
            child: const Text('Create login'),
          ),
        ],
      ),
    );
    name.dispose();
    identifier.dispose();
    password.dispose();
    if (details == null || !context.mounted) return;
    await performAction(context, widget.state, () async {
      await widget.state.api.post('/auth/sales-users', details);
    }, success: 'Sales staff login created');
    if (context.mounted) await _load();
  }

  Future<void> _delete(BuildContext context, Map user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove sales staff?'),
        content: Text(
          'Remove ${accountLabel(user, fallback: 'this person')} from sales staff? They will no longer be able to access this shop.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await performAction(context, widget.state, () async {
      await widget.state.api.delete('/auth/sales-users/${user['id']}');
    }, success: 'Sales staff removed');
    if (context.mounted) await _load();
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.title,
    required this.label,
    required this.onSignOut,
  });
  final String title;
  final String label;
  final VoidCallback onSignOut;
  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.all(15),
    child: Row(
      children: [
        const CircleAvatar(
          backgroundColor: Color(0xffe5f2ef),
          child: Icon(Icons.storefront_rounded, color: green),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
              ),
              Text(label, style: const TextStyle(color: muted, fontSize: 12)),
            ],
          ),
        ),
        TextButton(onPressed: onSignOut, child: const Text('Sign out')),
      ],
    ),
  );
}

class _SubscriptionCard extends StatelessWidget {
  const _SubscriptionCard({required this.subscription, required this.onTap});
  final Map<String, dynamic> subscription;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final status = '${subscription['status'] ?? 'loading'}';
    final days = subscription['daysRemaining'];
    final detail = status == 'trialing' && days is num
        ? (days == 0
              ? 'Your free trial has ended'
              : '${days.toInt()} days left in your free trial')
        : status == 'active'
        ? 'Your subscription is active'
        : status == 'expired'
        ? 'Your trial or subscription has ended'
        : 'Subscription details are unavailable';
    final shop = subscription['shop'] as Map?;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: SurfaceCard(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Color(0xfffff0dc),
              child: Icon(
                Icons.workspace_premium_outlined,
                color: Color(0xffac6a1b),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${shop?['name'] ?? 'Shop plan'}',
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    detail,
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            Text(
              status == 'trialing'
                  ? 'Trial'
                  : status == 'active'
                  ? 'Active'
                  : status == 'expired'
                  ? 'Expired'
                  : '—',
              style: const TextStyle(
                color: green,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, color: muted),
          ],
        ),
      ),
    );
  }
}

/// Opens the shop switcher; shows the current shop and how many shops the user has.
class _ShopsTile extends StatelessWidget {
  const _ShopsTile({required this.state});
  final AppState state;
  @override
  Widget build(BuildContext context) {
    final count = state.shops.length;
    final current = state.currentShop?['name'];
    return _OperationTile(
      icon: Icons.storefront_outlined,
      title: 'Your shops',
      subtitle: current == null
          ? 'Switch shops or add a new one'
          : '$current · $count shop${count == 1 ? '' : 's'}',
      tint: const Color(0xffe5f2ef),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ShopsScreen(state: state)),
      ),
    );
  }
}

/// Opens the optional app-lock (PIN) settings.
/// Opens the screen for adding or changing the phone number and email used
/// to sign in.
class _ContactTile extends StatelessWidget {
  const _ContactTile({required this.state});
  final AppState state;
  @override
  Widget build(BuildContext context) {
    final missing = state.phone == null
        ? 'Add a phone number too'
        : state.email == null
        ? 'Add an email too'
        : null;
    return _OperationTile(
      icon: Icons.contact_phone_outlined,
      title: 'Sign-in details',
      subtitle: [
        contactLine({'phone': state.phone, 'email': state.email}),
        if (missing != null) missing,
      ].where((part) => part.isNotEmpty).join(' · '),
      tint: const Color(0xffe5f2ef),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ContactScreen(state: state)),
      ),
    );
  }
}

class _AppLockTile extends StatelessWidget {
  const _AppLockTile({required this.state});
  final AppState state;
  @override
  Widget build(BuildContext context) {
    final lock = state.appLock;
    if (lock == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: lock,
      builder: (context, _) => _OperationTile(
        icon: Icons.lock_outline_rounded,
        title: 'App lock',
        subtitle: lock.enabled
            ? 'PIN on · locks when you leave Koo'
            : 'Off · add a PIN to protect Koo on this phone',
        tint: const Color(0xffe7eef8),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AppLockScreen(lock: lock)),
        ),
      ),
    );
  }
}

class _OperationTile extends StatelessWidget {
  const _OperationTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tint,
    required this.onTap,
  });
  final IconData icon;
  final String title, subtitle;
  final Color tint;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(18),
    child: SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: green),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(color: muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: muted),
        ],
      ),
    ),
  );
}

class _FormSheet extends StatelessWidget {
  const _FormSheet({required this.title, required this.child});
  final String title;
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
            15,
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

String? _required(String? value) =>
    (value ?? '').trim().isEmpty ? 'Required' : null;
String? _positiveAmount(String? value) {
  final amount = double.tryParse(value ?? '');
  return amount == null || amount <= 0 ? 'Enter an amount above zero' : null;
}

class _ExpenseFormSheet extends StatefulWidget {
  const _ExpenseFormSheet({required this.state, required this.parentContext});
  final AppState state;
  final BuildContext parentContext;
  @override
  State<_ExpenseFormSheet> createState() => _ExpenseFormSheetState();
}

class _ExpenseFormSheetState extends State<_ExpenseFormSheet> {
  final _description = TextEditingController();
  final _amount = TextEditingController();
  final _category = TextEditingController();
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _description.dispose();
    _amount.dispose();
    _category.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _FormSheet(
    title: 'Record an expense',
    child: Form(
      key: _form,
      child: Column(
        children: [
          TextFormField(
            controller: _description,
            decoration: const InputDecoration(labelText: 'What was it for?'),
            validator: _required,
          ),
          const SizedBox(height: 11),
          TextFormField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Amount'),
            validator: _positiveAmount,
          ),
          const SizedBox(height: 11),
          TextFormField(
            controller: _category,
            decoration: const InputDecoration(
              labelText: 'Category (optional)',
              hintText: 'Rent, transport, utilities',
            ),
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Save expense',
            icon: Icons.check_rounded,
            onPressed: () async {
              if (!_form.currentState!.validate()) return;
              final payload = {
                'description': _description.text.trim(),
                'amount': double.parse(_amount.text),
                if (_category.text.trim().isNotEmpty)
                  'category': _category.text.trim(),
              };
              FocusScope.of(context).unfocus();
              Navigator.pop(context);
              await performAction(widget.parentContext, widget.state, () async {
                await widget.state.api.post('/expenses', payload);
                await widget.state.refresh();
              }, success: 'Expense recorded');
            },
          ),
        ],
      ),
    ),
  );
}

class _CategoryFormSheet extends StatefulWidget {
  const _CategoryFormSheet({
    required this.state,
    required this.parentContext,
    this.item,
  });
  final AppState state;
  final BuildContext parentContext;
  final Map<String, dynamic>? item;
  @override
  State<_CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends State<_CategoryFormSheet> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _description;

  bool get _isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.item?['name']?.toString() ?? '');
    _description = TextEditingController(
      text: widget.item?['description']?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _FormSheet(
      title: _isEdit ? 'Edit category' : 'New category',
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Category name'),
              validator: _required,
            ),
            const SizedBox(height: 11),
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
              ),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: _isEdit ? 'Save changes' : 'Save category',
              icon: Icons.check_rounded,
              onPressed: () async {
                if (!_form.currentState!.validate()) return;
                final payload = {
                  'name': _name.text.trim(),
                  'description': _description.text.trim(),
                };
                FocusScope.of(context).unfocus();
                Navigator.pop(context);
                await performAction(
                  widget.parentContext,
                  widget.state,
                  () async {
                    if (_isEdit) {
                      await widget.state.api.patch(
                        '/categories/${widget.item!['id']}',
                        payload,
                      );
                    } else {
                      await widget.state.api.post('/categories', payload);
                    }
                    await widget.state.refresh();
                  },
                  success: _isEdit ? 'Category updated' : 'Category added',
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
