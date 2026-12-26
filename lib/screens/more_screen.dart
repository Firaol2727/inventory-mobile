import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../core/identity.dart';
import '../l10n/l10n.dart';
import '../widgets/common.dart';
import '../widgets/language_picker.dart';
import '../widgets/offline_banner.dart';
import 'app_lock_screen.dart';
import 'contact_screen.dart';
import 'delete_account_screen.dart';
import 'export_screen.dart';
import 'legal_screen.dart';
import 'records_screen.dart';
import 'requested_items_screen.dart';
import 'shops_screen.dart';
import 'staff_performance_screen.dart';
import 'summary_screen.dart';
import 'subscription_screen.dart';
import 'transfers_screen.dart';
import 'welcome_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key, required this.state});
  final AppState state;
  @override
  Widget build(BuildContext context) {
    if (!state.isOwner) {
      return CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: PageHeader(
              title: context.l10n.tabAccount,
              subtitle: context.l10n.moreStaffHeaderSubtitle,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _AccountCard(
                  title: context.l10n.moreSalesStaff,
                  label: state.accountLabel ?? '',
                  onSignOut: () => signOutChecked(context, state),
                ),
                const SizedBox(height: 12),
                _ShopsTile(state: state),
                const SizedBox(height: 8),
                _OperationTile(
                  icon: Icons.playlist_add_check_rounded,
                  title: context.l10n.moreCustomerRequests,
                  subtitle: context.l10n.moreCustomerRequestsSubtitle(
                    state.pendingRequestCount,
                  ),
                  tint: const Color(0xffe5f2ef),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RequestedItemsScreen(state: state),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _ContactTile(state: state),
                const SizedBox(height: 8),
                _AppLockTile(state: state),
                const SizedBox(height: 8),
                _LanguageTile(state: state),
                const SizedBox(height: 8),
                _AboutTile(state: state),
                const SizedBox(height: 8),
                const _LegalTile(),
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
            title: context.l10n.tabMore,
            subtitle: context.l10n.moreHeaderSubtitle,
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _AccountCard(
                title: context.l10n.moreShopOwner,
                label: state.accountLabel ?? '',
                onSignOut: () => signOutChecked(context, state),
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
              const SizedBox(height: 8),
              _LanguageTile(state: state),
              const SizedBox(height: 8),
              _AboutTile(state: state),
              const SizedBox(height: 8),
              const _LegalTile(),
              const SizedBox(height: 8),
              _OperationTile(
                icon: Icons.person_remove_outlined,
                title: context.l10n.deleteAccountTile,
                subtitle: context.l10n.deleteAccountTileSubtitle,
                tint: const Color(0xffffefed),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DeleteAccountScreen(state: state),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SectionTitle(context.l10n.moreShopOperations),
              const SizedBox(height: 11),
              _OperationTile(
                icon: Icons.local_shipping_outlined,
                title: context.l10n.moreReceivePurchase,
                subtitle: context.l10n.moreReceivePurchaseSubtitle,
                tint: const Color(0xfffff0dc),
                onTap: () => _showPurchase(context),
              ),
              const SizedBox(height: 8),
              _OperationTile(
                icon: Icons.playlist_add_check_rounded,
                title: context.l10n.moreCustomerRequests,
                subtitle: context.l10n.moreCustomerRequestsSubtitle(
                  state.pendingRequestCount,
                ),
                tint: const Color(0xffe5f2ef),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RequestedItemsScreen(state: state),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _OperationTile(
                icon: Icons.swap_horiz_rounded,
                title: context.l10n.moreTransferProducts,
                subtitle: context.l10n.moreTransferProductsSubtitle,
                tint: const Color(0xffe7eef8),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TransfersScreen(state: state),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _OperationTile(
                icon: Icons.fact_check_outlined,
                title: context.l10n.moreViewPurchases,
                subtitle: context.l10n.moreViewPurchasesSubtitle,
                tint: const Color(0xfffff0dc),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PurchasesScreen(state: state),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _OperationTile(
                icon: Icons.receipt_outlined,
                title: context.l10n.moreRecordExpense,
                subtitle: context.l10n.moreRecordExpenseSubtitle,
                tint: const Color(0xfff2eafa),
                onTap: () => _showExpense(context),
              ),
              const SizedBox(height: 8),
              _OperationTile(
                icon: Icons.request_quote_outlined,
                title: context.l10n.moreViewExpenses,
                subtitle: context.l10n.moreViewExpensesSubtitle,
                tint: const Color(0xfff2eafa),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExpensesScreen(state: state),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _OperationTile(
                icon: Icons.sell_outlined,
                title: context.l10n.moreManageCategories,
                subtitle: context.l10n.moreCategoryCount(
                  state.categories.length,
                ),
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
                title: context.l10n.moreStaffAccess,
                subtitle: context.l10n.moreStaffAccessSubtitle,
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
                title: context.l10n.moreStaffPerformance,
                subtitle: context.l10n.moreStaffPerformanceSubtitle,
                tint: const Color(0xffe5f2ef),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => StaffPerformanceScreen(state: state),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              _OperationTile(
                icon: Icons.summarize_outlined,
                title: context.l10n.summaryTile,
                subtitle: context.l10n.summaryTileSubtitle,
                tint: const Color(0xfff0ebf9),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SummaryScreen(state: state)),
                ),
              ),
              const SizedBox(height: 8),
              _OperationTile(
                icon: Icons.table_view_rounded,
                title: context.l10n.exportTile,
                subtitle: context.l10n.exportTileSubtitle,
                tint: const Color(0xffe7f3eb),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ExportScreen(state: state)),
                ),
              ),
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
      showMessage(context, context.l10n.moreAddProductsFirst, error: true);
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
  final Set<String> _fulfilledRequestIds = {};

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
    final pendingRequests = widget.state.requestedItems
        .whereType<Map>()
        .where((item) => item['status'] == 'PENDING')
        .toList();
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
      title: context.l10n.moreReceivePurchase,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _supplier,
            decoration: InputDecoration(
              labelText: context.l10n.moreSupplierOptional,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _notes,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: context.l10n.morePurchaseNotes,
              hintText: context.l10n.morePurchaseNotesHint,
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 15),
          if (pendingRequests.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xffeef6f4),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.morePurchaseRequestsTitle,
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.morePurchaseRequestsHint,
                    style: const TextStyle(color: muted, fontSize: 11.5),
                  ),
                  const SizedBox(height: 6),
                  for (final req in pendingRequests)
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _fulfilledRequestIds.contains('${req['id']}'),
                      onChanged: (checked) => setState(() {
                        final id = '${req['id']}';
                        if (checked == true) {
                          _fulfilledRequestIds.add(id);
                        } else {
                          _fulfilledRequestIds.remove(id);
                        }
                      }),
                      title: Text(
                        '${req['name']} (×${req['requestCount'] ?? 1})',
                        style: const TextStyle(
                          color: ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: '${req['notes'] ?? ''}'.trim().isEmpty
                          ? null
                          : Text(
                              '${req['notes']}',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          Text(
            context.l10n.moreDeliveredItems,
            style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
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
                        tooltip: context.l10n.remove,
                        icon: const Icon(Icons.remove_circle_outline_rounded),
                      ),
                      Text('$count'),
                      IconButton(
                        onPressed: () =>
                            setState(() => _counts[id] = count + 1),
                        tooltip: context.l10n.add,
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
                      decoration: InputDecoration(
                        labelText: context.l10n.moreUnitCost,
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
                Expanded(
                  child: Text(
                    context.l10n.morePurchaseTotal,
                    style: const TextStyle(color: muted),
                  ),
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
            label: context.l10n.moreReceiveStock,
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
                        context.l10n.moreEnterValidCost,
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
                          if (_fulfilledRequestIds.isNotEmpty)
                            'requestedItemIds': _fulfilledRequestIds.toList(),
                          'items': items,
                        });
                        await widget.state.refresh();
                      },
                      success: context.l10n.morePurchaseReceived,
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
      title: Text(
        context.l10n.moreCategories,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      actions: [
        IconButton(
          onPressed: () => _add(context),
          tooltip: context.l10n.moreNewCategory,
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    body: state.categories.isEmpty
        ? Center(
            child: EmptyState(
              title: context.l10n.moreNoCategories,
              message: context.l10n.moreNoCategoriesMessage,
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
                    subtitle.isEmpty
                        ? context.l10n.moreProductCategory
                        : subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => _edit(context, item),
                        tooltip: context.l10n.edit,
                        icon: const Icon(Icons.edit_outlined, size: 19),
                      ),
                      IconButton(
                        onPressed: () => _delete(context, item),
                        tooltip: context.l10n.delete,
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
        title: Text(context.l10n.moreDeleteCategoryTitle),
        content: Text(
          context.l10n.moreDeleteCategoryMessage('${item['name']}'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await performAction(context, state, () async {
      await state.api.delete('/categories/${item['id']}');
      await state.refresh();
    }, success: context.l10n.moreCategoryDeleted);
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
    appBar: AppBar(title: Text(context.l10n.moreSalesStaff)),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _add(context),
      icon: const Icon(Icons.person_add_alt_1_rounded),
      label: Text(context.l10n.moreAddSalesStaff),
    ),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : _error != null
        ? Center(
            child: Text(_error!, style: const TextStyle(color: muted)),
          )
        : _staff.isEmpty
        ? Center(
            child: EmptyState(
              title: context.l10n.moreNoSalesStaff,
              message: context.l10n.moreNoSalesStaffMessage,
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
                      accountLabel(user, fallback: context.l10n.moreSalesStaff),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                    subtitle: Text(
                      [
                        if ('${user['fullName'] ?? ''}'.trim().isNotEmpty)
                          contactLine(user),
                        context.l10n.moreSalesAccess,
                      ].where((part) => part.isNotEmpty).join(' · '),
                    ),
                    trailing: IconButton(
                      onPressed: () => _delete(context, user),
                      tooltip: context.l10n.delete,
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
    // The dialog owns its text fields, so nothing is disposed while it is
    // still sliding away.
    final details = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const _AddStaffDialog(),
    );
    if (details == null || !context.mounted) return;
    await performAction(context, widget.state, () async {
      await widget.state.api.post('/auth/sales-users', details);
    }, success: context.l10n.moreStaffCreated);
    if (context.mounted) await _load();
  }

  Future<void> _delete(BuildContext context, Map user) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.moreRemoveStaffTitle),
        content: Text(
          context.l10n.moreRemoveStaffMessage(
            accountLabel(user, fallback: context.l10n.moreThisPerson),
          ),
        ),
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
    if (confirmed != true || !context.mounted) return;
    await performAction(context, widget.state, () async {
      await widget.state.api.delete('/auth/sales-users/${user['id']}');
    }, success: context.l10n.moreStaffRemoved);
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
        TextButton(onPressed: onSignOut, child: Text(context.l10n.moreSignOut)),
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
    final l10n = context.l10n;
    final detail = status == 'trialing' && days is num
        ? (days == 0
              ? l10n.moreTrialEnded
              : l10n.moreTrialDaysLeft(days.toInt()))
        : status == 'active'
        ? l10n.moreSubscriptionActive
        : status == 'expired'
        ? l10n.moreSubscriptionEnded
        : l10n.moreSubscriptionUnavailable;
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
                    '${shop?['name'] ?? l10n.moreShopPlan}',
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
                  ? l10n.moreStatusTrial
                  : status == 'active'
                  ? l10n.moreStatusActive
                  : status == 'expired'
                  ? l10n.moreStatusExpired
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
      title: context.l10n.moreYourShops,
      subtitle: current == null
          ? context.l10n.moreShopsSubtitleNone
          : context.l10n.moreShopsSubtitle('$current', count),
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
        ? context.l10n.moreAddPhoneToo
        : state.email == null
        ? context.l10n.moreAddEmailToo
        : null;
    return _OperationTile(
      icon: Icons.contact_phone_outlined,
      title: context.l10n.moreSignInDetails,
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

/// Opens the welcome tour again.
class _AboutTile extends StatelessWidget {
  const _AboutTile({required this.state});
  final AppState state;
  @override
  Widget build(BuildContext context) => _OperationTile(
    icon: Icons.auto_awesome_rounded,
    title: context.l10n.welcomeAboutTile,
    subtitle: context.l10n.welcomeAboutSubtitle,
    tint: const Color(0xffe5f2ef),
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(
        builder: (tourContext) => WelcomeScreen(
          state: state,
          showLanguage: false,
          onDone: () => Navigator.pop(tourContext),
        ),
      ),
    ),
  );
}

/// Opens the Terms of Use and the Privacy Policy.
class _LegalTile extends StatelessWidget {
  const _LegalTile();
  @override
  Widget build(BuildContext context) => _OperationTile(
    icon: Icons.gavel_rounded,
    title: context.l10n.legalTitle,
    subtitle: context.l10n.legalTileSubtitle,
    tint: const Color(0xfff2eafa),
    onTap: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LegalScreen()),
    ),
  );
}

/// Opens the language picker; shows the language now in use.
class _LanguageTile extends StatelessWidget {
  const _LanguageTile({required this.state});
  final AppState state;
  @override
  Widget build(BuildContext context) => _OperationTile(
    icon: Icons.translate_rounded,
    title: context.l10n.language,
    subtitle: currentLanguageName(context, state),
    tint: const Color(0xfffff0dc),
    onTap: () => showLanguagePicker(context, state),
  );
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
        title: context.l10n.moreAppLock,
        subtitle: lock.enabled
            ? context.l10n.moreAppLockOn
            : context.l10n.moreAppLockOff,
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
    (value ?? '').trim().isEmpty ? KooLocalizations.current.moreRequired : null;
String? _positiveAmount(String? value) {
  final amount = double.tryParse(value ?? '');
  return amount == null || amount <= 0
      ? KooLocalizations.current.moreAmountAboveZero
      : null;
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
    title: context.l10n.moreRecordExpense,
    child: Form(
      key: _form,
      child: Column(
        children: [
          TextFormField(
            controller: _description,
            decoration: InputDecoration(
              labelText: context.l10n.moreExpenseWhatFor,
            ),
            validator: _required,
          ),
          const SizedBox(height: 11),
          TextFormField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: context.l10n.moreAmount),
            validator: _positiveAmount,
          ),
          const SizedBox(height: 11),
          TextFormField(
            controller: _category,
            decoration: InputDecoration(
              labelText: context.l10n.moreCategoryOptional,
              hintText: context.l10n.moreExpenseCategoryHint,
            ),
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: context.l10n.moreSaveExpense,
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
              }, success: context.l10n.moreExpenseRecorded);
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
      title: _isEdit
          ? context.l10n.moreEditCategory
          : context.l10n.moreNewCategory,
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _name,
              decoration: InputDecoration(
                labelText: context.l10n.moreCategoryName,
              ),
              validator: _required,
            ),
            const SizedBox(height: 11),
            TextFormField(
              controller: _description,
              decoration: InputDecoration(
                labelText: context.l10n.moreDescriptionOptional,
              ),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              label: _isEdit
                  ? context.l10n.moreSaveChanges
                  : context.l10n.moreSaveCategory,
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
                  success: _isEdit
                      ? context.l10n.moreCategoryUpdated
                      : context.l10n.moreCategoryAdded,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Asks for a new sales staff member's name, sign-in and password.
class _AddStaffDialog extends StatefulWidget {
  const _AddStaffDialog();

  @override
  State<_AddStaffDialog> createState() => _AddStaffDialogState();
}

class _AddStaffDialogState extends State<_AddStaffDialog> {
  final _name = TextEditingController();
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _name.dispose();
    _identifier.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.moreAddSalesStaff),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.moreFullNameOptional),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _identifier,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l10n.morePhoneOrEmail,
                hintText: l10n.morePhoneOrEmailHint,
                helperText: l10n.moreStaffSignInHelper,
              ),
              validator: validateIdentifier,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _password,
              obscureText: true,
              decoration: InputDecoration(labelText: l10n.moreStaffPassword),
              validator: (value) => (value?.length ?? 0) >= 10
                  ? null
                  : l10n.morePasswordTooShort,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            Navigator.pop(context, {
              'identifier': _identifier.text.trim(),
              'password': _password.text,
              'fullName': _name.text.trim(),
            });
          },
          child: Text(l10n.moreCreateLogin),
        ),
      ],
    );
  }
}
