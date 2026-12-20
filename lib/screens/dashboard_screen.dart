import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../l10n/l10n.dart';
import '../widgets/common.dart';
import '../widgets/offline_banner.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final report = state.dashboard;
    final stock = report['stock'] as Map? ?? {};
    final lowCount = asNum(report['lowStockProducts']);
    final l10n = context.l10n;
    return RefreshIndicator(
      onRefresh: state.refresh,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: PageHeader(
              title: l10n.tabOverview,
              subtitle: l10n.dashboardSubtitle,
              action: IconButton.filledTonal(
                onPressed: () => signOutChecked(context, state),
                icon: const Icon(Icons.logout_rounded),
                tooltip: l10n.dashboardSignOut,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 26),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Container(
                  padding: const EdgeInsets.all(21),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xff12675e), Color(0xff208b7d)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.dashboardTodaysSales,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .16),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              l10n.dashboardTodayBadge,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                letterSpacing: .8,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      Text(
                        money(report['salesRevenue']),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.9,
                        ),
                      ),
                      const SizedBox(height: 17),
                      Container(
                        height: 1,
                        color: Colors.white.withValues(alpha: .2),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: _HeroStat(
                              label: l10n.dashboardGrossProfit,
                              value: money(report['grossProfit']),
                              icon: Icons.trending_up_rounded,
                            ),
                          ),
                          const SizedBox(width: 18),
                          Expanded(
                            child: _HeroStat(
                              label: l10n.dashboardNetProfit,
                              value: money(report['netProfit']),
                              icon: Icons.account_balance_wallet_outlined,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                SectionTitle(l10n.dashboardQuickActions),
                const SizedBox(height: 12),
                IntrinsicHeight(
                  child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _ActionTile(
                        icon: Icons.point_of_sale_rounded,
                        label: l10n.dashboardNewSale,
                        color: const Color(0xffe5f2ef),
                        onTap: () => state.setTab(2),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ActionTile(
                        icon: Icons.add_box_outlined,
                        label: l10n.dashboardAddProduct,
                        color: const Color(0xffe9eef8),
                        onTap: () => state.setTab(1),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _ActionTile(
                        icon: Icons.local_shipping_outlined,
                        label: l10n.dashboardReceiveStock,
                        color: const Color(0xfffff1dd),
                        onTap: () => state.setTab(4),
                      ),
                    ),
                  ],
                  ),
                ),
                const SizedBox(height: 23),
                SectionTitle(
                  l10n.dashboardStockSnapshot,
                  trailing: TextButton(
                    onPressed: () => state.setTab(1),
                    child: Text(l10n.dashboardViewAll),
                  ),
                ),
                const SizedBox(height: 10),
                SurfaceCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 17,
                    vertical: 15,
                  ),
                  child: Column(
                    children: [
                      _SnapshotRow(
                        icon: Icons.inventory_2_outlined,
                        label: l10n.dashboardUnitsInStock,
                        value: '${stock['units'] ?? 0}',
                        tint: const Color(0xffe8f1f8),
                      ),
                      const Divider(height: 23, color: line),
                      _SnapshotRow(
                        icon: Icons.payments_outlined,
                        label: l10n.dashboardStockCostValue,
                        value: money(stock['costValue']),
                        tint: const Color(0xfff0ebf9),
                      ),
                      const Divider(height: 23, color: line),
                      _SnapshotRow(
                        icon: Icons.warning_amber_rounded,
                        label: l10n.dashboardAtReorderLevel,
                        value: '$lowCount',
                        tint: lowCount > 0
                            ? const Color(0xffffefdf)
                            : const Color(0xffe8f3eb),
                        valueColor: lowCount > 0
                            ? const Color(0xffb36b16)
                            : green,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 23),
                SectionTitle(l10n.dashboardRecentSales),
                const SizedBox(height: 10),
                if (state.sales.isEmpty)
                  SurfaceCard(
                    child: EmptyState(
                      title: l10n.dashboardNoSales,
                      message: l10n.dashboardNoSalesMessage,
                      icon: Icons.receipt_long_outlined,
                    ),
                  )
                else
                  ...state.sales
                      .take(4)
                      .map(
                        (sale) => Padding(
                          padding: const EdgeInsets.only(bottom: 9),
                          child: _RecentSale(
                            sale: Map<String, dynamic>.from(sale as Map),
                          ),
                        ),
                      ),
                const SizedBox(height: 15),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label,
    required this.value,
    required this.icon,
  });
  final String label, value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: Colors.white70, size: 18),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(18),
    onTap: onTap,
    child: Container(
      // Grows with the text size instead of clipping the label.
      constraints: const BoxConstraints(minHeight: 94),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 37,
            height: 37,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: green, size: 21),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: ink,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

class _SnapshotRow extends StatelessWidget {
  const _SnapshotRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.tint,
    this.valueColor,
  });
  final IconData icon;
  final String label, value;
  final Color tint;
  final Color? valueColor;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 35,
        height: 35,
        decoration: BoxDecoration(
          color: tint,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, size: 18, color: green),
      ),
      const SizedBox(width: 11),
      Expanded(
        child: Text(label, style: const TextStyle(color: muted, fontSize: 13)),
      ),
      Text(
        value,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: valueColor ?? ink,
          fontSize: 14,
        ),
      ),
    ],
  );
}

class _RecentSale extends StatelessWidget {
  const _RecentSale({required this.sale});
  final Map<String, dynamic> sale;
  @override
  Widget build(BuildContext context) {
    final isVoided = sale['status'] == 'VOIDED';
    final seller = saleSellerLabel(sale);
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xffeaf3f1),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.receipt_outlined, color: green, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  saleItemsSummary(sale),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${dateLabel(sale['createdAt'])}${seller != null ? ' · $seller' : ''}${isVoided ? ' · ${context.l10n.dashboardVoided}' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: muted, fontSize: 11),
                ),
              ],
            ),
          ),
          Text(
            money(sale['totalAmount']),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: isVoided ? muted : ink,
            ),
          ),
        ],
      ),
    );
  }
}
