import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../l10n/l10n.dart';
import '../widgets/common.dart';
import 'transfers_screen.dart';

/// Lists every shop the signed-in user belongs to, lets them switch between
/// them, and lets them add a new shop (up to the owner limit).
class ShopsScreen extends StatelessWidget {
  const ShopsScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.shopsTitle),
        actions: [
          if (state.isOwner && state.transferTargetShops.isNotEmpty)
            IconButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => TransfersScreen(state: state)),
              ),
              icon: const Icon(Icons.swap_horiz_rounded),
              tooltip: context.l10n.moreTransferProducts,
            ),
        ],
      ),
      floatingActionButton: state.canCreateShops
          ? FloatingActionButton.extended(
              onPressed: () => _add(context),
              icon: const Icon(Icons.add_business_outlined),
              label: Text(context.l10n.shopsAdd),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () => state.runAction(state.refresh),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 90),
          children: [
            Text(
              state.canCreateShops
                  ? context.l10n.shopsOwnerSummary(
                      state.ownedShopCount,
                      state.maxOwnedShops,
                    )
                  : context.l10n.shopsStaffSummary,
              style: const TextStyle(color: muted, fontSize: 13),
            ),
            const SizedBox(height: 14),
            if (state.shops.isEmpty)
              EmptyState(
                title: context.l10n.shopsNoneFound,
                message: context.l10n.shopsPullToRefresh,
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
      success: context.l10n.shopsSwitchedTo('${shop['name']}'),
    );
    if (context.mounted && state.currentShop?['id'] == shop['id']) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> _add(BuildContext context) async {
    final l10n = context.l10n;
    if (!state.canAddShop) {
      showMessage(
        context,
        l10n.shopsLimitReached(state.maxOwnedShops),
        error: true,
      );
      return;
    }
    // The dialog owns its text field, so nothing is disposed while it is still
    // sliding away.
    final shopName = await showDialog<String>(
      context: context,
      builder: (_) => const _AddShopDialog(),
    );
    if (shopName == null || !context.mounted) return;
    final before = state.currentShop?['id'];
    await performAction(
      context,
      state,
      () => state.createShop(shopName),
      success: l10n.shopsCreated(shopName),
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
    final l10n = context.l10n;
    final role = shop['role'] == 'OWNER'
        ? l10n.shopsRoleOwner
        : l10n.shopsRoleSales;
    final status = (shop['subscription'] as Map?)?['status'];
    final planLabel = switch (status) {
      'trialing' => l10n.shopsPlanTrial,
      'active' => l10n.shopsPlanActive,
      'expired' => l10n.shopBarNoPlan,
      'past_due' => l10n.shopsPlanOverdue,
      'canceled' => l10n.shopsPlanCanceled,
      _ => l10n.shopsPlanUnknown,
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
              ? Text(
                  l10n.shopsCurrent,
                  style: const TextStyle(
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

/// Asks for the name of a new shop. Returns the trimmed name, or null.
class _AddShopDialog extends StatefulWidget {
  const _AddShopDialog();

  @override
  State<_AddShopDialog> createState() => _AddShopDialogState();
}

class _AddShopDialogState extends State<_AddShopDialog> {
  final _name = TextEditingController();
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.shopsAddDialogTitle),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.shopsNameLabel),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return l10n.shopsNameEmpty;
                if (text.length > 180) return l10n.shopsNameTooLong(180);
                return null;
              },
            ),
            const SizedBox(height: 12),
            Text(
              l10n.shopsNewShopNote,
              style: const TextStyle(color: muted, fontSize: 12),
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
            Navigator.pop(context, _name.text.trim());
          },
          child: Text(l10n.shopsCreate),
        ),
      ],
    );
  }
}
