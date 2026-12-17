import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/app_state.dart';
import '../l10n/l10n.dart';

const ink = Color(0xff182523);
const muted = Color(0xff75817e);
const green = Color(0xff177e73);
const line = Color(0xffe8ecea);
const currencyCode = String.fromEnvironment(
  'CURRENCY_CODE',
  defaultValue: 'ETB',
);

double asDouble(dynamic value, [double fallback = 0]) {
  if (value is num) return value.toDouble();
  if (value == null) return fallback;
  return double.tryParse('$value') ?? fallback;
}

num asNum(dynamic value, [num fallback = 0]) {
  if (value is num) return value;
  if (value == null) return fallback;
  return num.tryParse('$value') ?? fallback;
}

String money(dynamic value) {
  final amount = asDouble(value);
  return '$currencyCode ${amount.toStringAsFixed(2)}';
}

String compactMoney(dynamic value) {
  final amount = asDouble(value);
  if (amount.abs() >= 1000000) {
    return '${(amount / 1000000).toStringAsFixed(1)}m';
  }
  if (amount.abs() >= 10000) {
    return '${(amount / 1000).toStringAsFixed(1)}k';
  }
  return amount.toStringAsFixed(0);
}

/// When a product's current stock arrived: its last received purchase, or, if
/// it was never received, when it was added. Null when neither is known.
DateTime? stockSince(Map product) => DateTime.tryParse(
  '${product['lastPurchasedAt'] ?? product['createdAt']}',
)?.toLocal();

/// Whole calendar days from [since] to [now] (0 on the same day).
int daysInShop(DateTime since, [DateTime? now]) {
  final today = DateUtils.dateOnly(now ?? DateTime.now());
  final days = today.difference(DateUtils.dateOnly(since)).inDays;
  return days < 0 ? 0 : days;
}

/// A date as "12 Nov 2026" in the app's language.
String dayLabel(DateTime date) {
  final months = KooLocalizations.current.monthsShort.split(' ');
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String dateLabel(dynamic value) {
  final date = DateTime.tryParse('$value')?.toLocal();
  if (date == null) return '';
  final months = KooLocalizations.current.monthsShort.split(' ');
  return '${date.day} ${months[date.month - 1]} · ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

String? saleSellerLabel(Map sale) {
  final user = sale['user'] as Map?;
  if (user == null) return null;
  final fullName = '${user['fullName'] ?? ''}'.trim();
  if (fullName.isNotEmpty) return fullName;
  for (final key in ['email', 'phone']) {
    final value = '${user[key] ?? ''}'.trim();
    if (value.isNotEmpty) return value;
  }
  return null;
}

String saleItemsSummary(Map sale) {
  final items = sale['items'] as List? ?? [];
  if (items.isEmpty) {
    return '${sale['receiptNumber'] ?? KooLocalizations.current.saleFallback}';
  }
  return items
      .map((raw) {
        final item = raw as Map;
        final product = item['product'] as Map?;
        final name =
            '${product?['name'] ?? KooLocalizations.current.itemFallback}';
        final qty = asNum(item['quantity']);
        return '$name × $qty';
      })
      .join(', ');
}

class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
  });
  final String title;
  final String? subtitle;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.7,
                  color: ink,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 5),
                Text(
                  subtitle!,
                  style: const TextStyle(color: muted, fontSize: 13),
                ),
              ],
            ],
          ),
        ),
        if (action != null) action!,
      ],
    ),
  );
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.color,
  });
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  @override
  Widget build(BuildContext context) => Card(
    color: color,
    child: Padding(padding: padding, child: child),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: ink,
          ),
        ),
      ),
      if (trailing != null) trailing!,
    ],
  );
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool expand;
  @override
  Widget build(BuildContext context) {
    final button = FilledButton.icon(
      onPressed: loading ? null : onPressed,
      icon: loading
          ? const SizedBox.square(
              dimension: 17,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(icon ?? Icons.arrow_forward_rounded, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inventory_2_outlined,
  });
  final String title;
  final String message;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 35, horizontal: 22),
    child: Column(
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: const Color(0xffeaf3f1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(icon, color: green, size: 27),
        ),
        const SizedBox(height: 15),
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
            color: ink,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: muted, height: 1.45),
        ),
      ],
    ),
  );
}

void showMessage(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      backgroundColor: error ? const Color(0xffb54742) : ink,
    ),
  );
}

Future<void> performAction(
  BuildContext context,
  AppState state,
  Future<void> Function() action, {
  String? success,
}) async {
  try {
    await state.runAction(action);
    if (context.mounted) {
      showMessage(context, success ?? context.l10n.saved);
    }
  } on ApiException catch (e) {
    if (context.mounted) showMessage(context, e.message, error: true);
  } catch (e) {
    if (context.mounted) showMessage(context, e.toString(), error: true);
  }
}

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
