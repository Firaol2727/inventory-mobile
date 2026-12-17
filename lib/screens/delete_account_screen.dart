import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/app_state.dart';
import '../l10n/l10n.dart';
import '../widgets/common.dart';
import 'export_screen.dart';

/// Lets a shop owner delete their account (More → Delete account). The server
/// closes the account and every shop the owner owns; this phone then signs out.
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key, required this.state});
  final AppState state;
  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  final _form = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _confirmed = false;
  bool _showConfirmError = false;
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final passwordOk = _form.currentState!.validate();
    setState(() => _showConfirmError = !_confirmed);
    if (!passwordOk || !_confirmed) return;
    final sure = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteAccountDialogTitle),
        content: Text(l10n.deleteAccountDialogMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const ValueKey('delete-account-confirm'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xffb3261e),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.deleteAccountDialogConfirm),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await widget.state.deleteAccount(_password.text);
      messenger.showSnackBar(SnackBar(content: Text(l10n.deleteAccountDone)));
      // Signed out: back to the first screen, which now shows sign-in.
      navigator.popUntil((route) => route.isFirst);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = widget.state;
    final unsent = state.pendingSales.length;
    final ownedShops = [
      for (final raw in state.shops)
        if (raw is Map && raw['role'] == 'OWNER') '${raw['name']}',
    ];
    Widget point(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: muted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: ink, height: 1.45, fontSize: 14),
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.deleteAccountTile)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.deleteAccountIntro,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                point(Icons.logout_rounded, l10n.deleteAccountPointSignOut),
                point(Icons.history_rounded, l10n.deleteAccountPointKept),
                point(Icons.money_off_rounded, l10n.deleteAccountPointRefund),
                point(
                  Icons.contact_phone_outlined,
                  l10n.deleteAccountPointContact,
                ),
                if (ownedShops.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  SectionTitle(l10n.deleteAccountShops),
                  const SizedBox(height: 8),
                  SurfaceCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    child: Column(
                      children: [
                        for (final name in ownedShops)
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(
                              Icons.storefront_outlined,
                              color: muted,
                            ),
                            title: Text(
                              name,
                              style: const TextStyle(
                                color: ink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xffe6f4f1),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.deleteAccountDownloadHint,
                        style: const TextStyle(color: ink, height: 1.45),
                      ),
                      const SizedBox(height: 6),
                      TextButton.icon(
                        key: const ValueKey('delete-account-export'),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          foregroundColor: green,
                        ),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ExportScreen(state: state),
                          ),
                        ),
                        icon: const Icon(Icons.download_rounded, size: 18),
                        label: Text(l10n.exportButton),
                      ),
                    ],
                  ),
                ),
                if (unsent > 0)
                  Container(
                    margin: const EdgeInsets.only(top: 14),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: const Color(0xfffff3e2),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Text(
                      l10n.deleteAccountUnsent(unsent),
                      style: const TextStyle(
                        color: Color(0xff8a5410),
                        height: 1.4,
                      ),
                    ),
                  ),
                const SizedBox(height: 18),
                CheckboxListTile(
                  key: const ValueKey('delete-account-checkbox'),
                  value: _confirmed,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: const Color(0xffb3261e),
                  onChanged: _busy
                      ? null
                      : (value) => setState(() {
                          _confirmed = value ?? false;
                          if (_confirmed) _showConfirmError = false;
                        }),
                  title: Text(
                    l10n.deleteAccountConfirm,
                    style: const TextStyle(color: ink, fontSize: 14),
                  ),
                  subtitle: _showConfirmError
                      ? Text(
                          l10n.deleteAccountConfirmNeeded,
                          style: const TextStyle(color: Color(0xffa63f39)),
                        )
                      : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  key: const ValueKey('delete-account-password'),
                  controller: _password,
                  obscureText: _obscure,
                  autofillHints: const [AutofillHints.password],
                  decoration: InputDecoration(
                    labelText: l10n.contactCurrentPasswordLabel,
                    helperText: l10n.deleteAccountPasswordHelper,
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      tooltip: _obscure ? l10n.showPassword : l10n.hidePassword,
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (value) => (value ?? '').isEmpty
                      ? l10n.contactCurrentPasswordEmpty
                      : null,
                ),
                if (_error != null)
                  Container(
                    margin: const EdgeInsets.only(top: 14),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: const Color(0xffffefed),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: Color(0xffa63f39),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
                const SizedBox(height: 22),
                FilledButton.icon(
                  key: const ValueKey('delete-account-button'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xffb3261e),
                    minimumSize: const Size(0, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  // Offline sales would be lost: let them send first.
                  onPressed: _busy || unsent > 0 ? null : _delete,
                  icon: _busy
                      ? const SizedBox.square(
                          dimension: 17,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.delete_forever_rounded, size: 19),
                  label: Text(
                    l10n.deleteAccountButton,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
