import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../widgets/common.dart';

/// Lists every shop the signed-in user belongs to, lets them switch between
/// them, and lets them add a new shop (up to the owner limit).
class ShopsScreen extends StatelessWidget {
  const ShopsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text('Your shops')),
      floatingActionButton: state.canCreateShops
          ? FloatingActionButton.extended(
              onPressed: () => _add(context),
              icon: const Icon(Icons.add_business_outlined),
              label: const Text('Add shop'),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () => state.runAction(state.refresh),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 90),
          children: [
            Text(
              state.canCreateShops
                  ? 'You own ${state.ownedShopCount} of ${state.maxOwnedShops} shops. '
                        'Each shop has its own stock, staff and subscription.'
                  : 'Shops you work in. Only shop owners can add shops.',
              style: const TextStyle(color: muted, fontSize: 13),
            ),
            const SizedBox(height: 14),
            if (state.shops.isEmpty)
              const EmptyState(
                title: 'No shops found',
                message: 'Pull down to refresh.',
                icon: Icons.storefront_outlined,
              ),
            for (final shop in state.shops.cast<Map>()) ...[
              _ShopTile(
                shop: shop,
                onTap: shop['current'] == true
                    ? null
                    : () => _switch(context, shop),
              ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    ),
  );

  Future<void> _switch(BuildContext context, Map shop) async {
    await performAction(
      context,
      state,
      () => state.switchShop('${shop['id']}'),
      success: 'Switched to ${shop['name']}',
    );
    if (context.mounted && state.currentShop?['id'] == shop['id']) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> _add(BuildContext context) async {
    if (!state.canAddShop) {
      showMessage(
        context,
        'You can own up to ${state.maxOwnedShops} shops.',
        error: true,
      );
      return;
    }
    final name = TextEditingController();
    final form = GlobalKey<FormState>();
    final shopName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add a shop'),
        content: Form(
          key: form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: name,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Shop name'),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Enter a shop name';
                  if (text.length > 180) return 'Use at most 180 characters';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              const Text(
                'New shops need a subscription before you can record stock '
                'or sales. You can choose a plan right after creating it.',
                style: TextStyle(color: muted, fontSize: 12),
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
              Navigator.pop(dialogContext, name.text.trim());
            },
            child: const Text('Create shop'),
          ),
        ],
      ),
    );
    name.dispose();
    if (shopName == null || !context.mounted) return;
    final before = state.currentShop?['id'];
    await performAction(
      context,
      state,
      () => state.createShop(shopName),
      success: '$shopName created. Choose a plan to start using it.',
    );
    if (context.mounted && state.currentShop?['id'] != before) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }
}

class _ShopTile extends StatelessWidget {
  const _ShopTile({required this.shop, required this.onTap});
  final Map shop;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final current = shop['current'] == true;
    final role = shop['role'] == 'OWNER' ? 'Owner' : 'Sales staff';
    final status = (shop['subscription'] as Map?)?['status'];
    final planLabel = switch (status) {
      'trialing' => 'Free trial',
      'active' => 'Active plan',
      'expired' => 'No active plan',
      'past_due' => 'Payment overdue',
      'canceled' => 'Canceled',
      _ => 'Plan unknown',
    };
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: SurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: current ? green : const Color(0xffe5f2ef),
            child: Icon(
              Icons.storefront_rounded,
              color: current ? Colors.white : green,
            ),
          ),
          title: Text(
            '${shop['name']}',
            style: const TextStyle(fontWeight: FontWeight.w700, color: ink),
          ),
          subtitle: Text('$role · $planLabel'),
          trailing: current
              ? const Text(
                  'Current',
                  style: TextStyle(
                    color: green,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                )
              : const Icon(Icons.chevron_right_rounded, color: muted),
        ),
      ),
    );
  }
}
