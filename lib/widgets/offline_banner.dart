import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../l10n/l10n.dart';
import 'common.dart';

/// Strip under the shop bar while Koo is offline or has sales to send.
/// Hidden when everything is online and synced.
class OfflineBanner extends StatefulWidget {
  const OfflineBanner({super.key, required this.state, this.onOpenSales});
  final AppState state;

  /// Opens the Sales tab, where refused offline sales can be fixed.
  final VoidCallback? onOpenSales;

  @override
  State<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends State<OfflineBanner> {
  bool _checking = false;

  Future<void> _tryAgain() async {
    setState(() => _checking = true);
    final online = await widget.state.checkConnection();
    if (!mounted) return;
    setState(() => _checking = false);
    final l10n = context.l10n;
    showMessage(
      context,
      online ? l10n.offlineBackOnline : l10n.offlineStillOffline,
      error: !online,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final l10n = context.l10n;
    final waiting = state.waitingSaleCount;
    final failed = state.failedSaleCount;

    final Color background;
    final Color foreground;
    final IconData icon;
    final String title;
    final List<String> lines = [];
    Widget? action;

    if (state.isOffline) {
      background = const Color(0xfffff3e2);
      foreground = const Color(0xff8a4f0e);
      icon = Icons.cloud_off_rounded;
      title = l10n.offlineBannerTitle;
      lines.add(l10n.offlineBannerBody);
      if (waiting > 0) lines.add(l10n.offlineWaiting(waiting));
      if (state.lastSyncedAt != null) {
        lines.add(
          l10n.offlineLastUpdated(
            dateLabel(state.lastSyncedAt!.toIso8601String()),
          ),
        );
      }
      action = _checking
          ? const _Spinner(color: Color(0xff8a4f0e))
          : TextButton(
              key: const ValueKey('offline-try-again'),
              onPressed: _tryAgain,
              style: TextButton.styleFrom(foregroundColor: foreground),
              child: Text(l10n.offlineTryAgain, textAlign: TextAlign.center),
            );
    } else if (waiting > 0) {
      background = const Color(0xffe6f4f1);
      foreground = green;
      icon = Icons.cloud_upload_rounded;
      title = state.syncing
          ? l10n.offlineSyncing
          : l10n.offlineWaiting(waiting);
      action = state.syncing
          ? const _Spinner(color: green)
          : TextButton(
              onPressed: _tryAgain,
              style: TextButton.styleFrom(foregroundColor: foreground),
              child: Text(l10n.offlineTryAgain, textAlign: TextAlign.center),
            );
    } else if (failed > 0) {
      background = const Color(0xfffbeceb);
      foreground = const Color(0xff9c3f3a);
      icon = Icons.error_outline_rounded;
      title = l10n.offlineFailed(failed);
      lines.add(l10n.offlineFailedHint);
      if (widget.onOpenSales != null) {
        action = TextButton(
          onPressed: widget.onOpenSales,
          style: TextButton.styleFrom(foregroundColor: foreground),
          child: Text(l10n.offlineOpenSales, textAlign: TextAlign.center),
        );
      }
    } else {
      return const SizedBox.shrink();
    }

    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        key: const ValueKey('offline-banner'),
        width: double.infinity,
        color: background,
        padding: const EdgeInsets.fromLTRB(16, 9, 8, 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(icon, color: foreground, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: foreground,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  for (final line in lines)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        line,
                        style: TextStyle(color: foreground, fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),
            if (action != null) ...[
              const SizedBox(width: 4),
              // Long Oromo/Amharic labels wrap instead of pushing the text out.
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 104),
                child: action,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner({required this.color});
  final Color color;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14),
    child: SizedBox(
      width: 18,
      height: 18,
      child: CircularProgressIndicator(strokeWidth: 2.2, color: color),
    ),
  );
}

/// Signs out, first warning when sales recorded offline are still on the phone.
Future<void> signOutChecked(BuildContext context, AppState state) async {
  final count = state.pendingSales.length;
  if (count > 0) {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.offlineSignOutTitle),
        content: Text(l10n.offlineSignOutMessage(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const ValueKey('offline-sign-out'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.offlineSignOut),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
  }
  await state.signOut();
}
