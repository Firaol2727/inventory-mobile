import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../screens/shops_screen.dart';
import '../l10n/l10n.dart';
import 'common.dart';

/// Always-visible strip at the top of the app showing which shop every
/// action applies to. Tapping it opens the shop switcher.
class ActiveShopBar extends StatelessWidget {
  const ActiveShopBar({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final shop = state.currentShop;
    final name =
        shop?['name'] ??
        (state.subscription['shop'] as Map?)?['name'] ??
        context.l10n.shopBarLoading;
    final status =
        (shop?['subscription'] as Map?)?['status'] ??
        state.subscription['status'];
    final hasPlan = status == 'trialing' || status == 'active';
    final multiple = state.shops.length > 1;

    return Material(
      color: green,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ShopsScreen(state: state)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 9, 12, 9),
          child: Row(
            children: [
              const Icon(
                Icons.storefront_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.l10n.shopBarActive,
                      style: const TextStyle(color: Color(0xffcfe8e3), fontSize: 11),
                    ),
                    Text(
                      '$name',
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
              if (status != null && !hasPlan) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xfffff0dc),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    context.l10n.shopBarNoPlan,
                    style: const TextStyle(
                      color: Color(0xff8a520f),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Text(
                multiple
                    ? context.l10n.shopBarSwitch
                    : context.l10n.shopBarShops,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
