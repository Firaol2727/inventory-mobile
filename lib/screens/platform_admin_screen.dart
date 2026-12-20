import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../l10n/l10n.dart';
import '../widgets/common.dart';
import '../widgets/payment_account_tile.dart';

class PlatformAdminScreen extends StatefulWidget {
  const PlatformAdminScreen({super.key, required this.state});
  final AppState state;

  @override
  State<PlatformAdminScreen> createState() => _PlatformAdminScreenState();
}

class _PlatformAdminScreenState extends State<PlatformAdminScreen> {
  List<dynamic> _plans = [];
  List<dynamic> _requests = [];

  /// Koo's Telebirr and CBE accounts (always both, set up or not).
  List<dynamic> _accounts = [];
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
      final results = await Future.wait([
        widget.state.api.get('/platform/subscription-plans'),
        widget.state.api.get(
          '/platform/payment-requests',
          query: {'status': 'pending'},
        ),
        widget.state.api.get('/platform/payment-accounts'),
      ]);
      if (!mounted) return;
      setState(() {
        _plans = List<dynamic>.from(results[0] as List);
        _requests = List<dynamic>.from(results[1] as List);
        _accounts = List<dynamic>.from(results[2] as List);
      });
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        PageHeader(
          title: l10n.adminTitle,
          subtitle: l10n.adminSubtitle,
          action: IconButton(
            onPressed: widget.state.signOut,
            tooltip: l10n.adminSignOut,
            icon: const Icon(Icons.logout_rounded),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              children: [
                if (_error != null)
                  SurfaceCard(
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Color(0xffa63f39)),
                    ),
                  ),
                SectionTitle(l10n.adminPaymentAccountsSection),
                const SizedBox(height: 4),
                Text(
                  l10n.adminPaymentAccountsHint,
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
                const SizedBox(height: 10),
                ..._accounts.map((raw) => _accountCard(raw as Map)),
                const SizedBox(height: 18),
                SectionTitle(l10n.adminPlansSection),
                const SizedBox(height: 10),
                if (_plans.isEmpty && _loading)
                  const Center(child: CircularProgressIndicator()),
                ..._plans.map((raw) => _planCard(raw as Map)),
                const SizedBox(height: 18),
                SectionTitle(
                  l10n.adminPendingSection,
                  trailing: Text(
                    '${_requests.length}',
                    style: const TextStyle(color: muted),
                  ),
                ),
                const SizedBox(height: 10),
                if (_requests.isEmpty)
                  SurfaceCard(
                    child: Text(
                      l10n.adminNoPending,
                      style: const TextStyle(color: muted),
                    ),
                  )
                else
                  ..._requests.map((raw) => _paymentCard(raw as Map)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _planCard(Map plan) {
    final l10n = context.l10n;
    final months = asNum(plan['durationMonths']).toInt();
    final price = plan['price'] == null
        ? l10n.adminPriceNotSet
        : '${plan['currency']} ${asDouble(plan['price']).toStringAsFixed(2)}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SurfaceCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: Color(0xffe7eef8),
              child: Icon(Icons.sell_outlined, color: green),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.adminPlanLine(months, price),
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    plan['active'] == true
                        ? l10n.adminPlanAvailable
                        : l10n.adminPlanHidden,
                    style: const TextStyle(color: muted, fontSize: 11),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _editPlan(plan),
              tooltip: l10n.adminEditPlan,
              icon: const Icon(Icons.edit_outlined, color: green),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paymentCard(Map request) {
    final l10n = context.l10n;
    final months = asNum(request['durationMonths']).toInt();
    final channel = switch (request['paymentChannel']) {
      'bank_transfer' => l10n.adminChannelBank,
      'mobile_money' => l10n.adminChannelMobileMoney,
      'other' => l10n.adminChannelOther,
      final other => '$other'.replaceAll('_', ' '),
    };
    final payer =
        '${'${request['payerName']}'.replaceAll('_', ' ')} · $channel';
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: SurfaceCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.adminRequestTitle('${request['shopName']}', months),
              style: const TextStyle(color: ink, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 5),
            Text(
              '${request['currency']} ${asDouble(request['amount']).toStringAsFixed(2)} · $payer',
              style: const TextStyle(color: muted, fontSize: 12),
            ),
            Text(
              l10n.adminProviderAndTransaction(
                '${request['bankOrProvider'] ?? '—'}',
                '${request['transactionNumber']}',
              ),
              style: const TextStyle(color: muted, fontSize: 12),
            ),
            Text(
              l10n.adminOwner(
                '${request['requestedBy']?['fullName'] ?? request['requestedBy']?['email'] ?? request['requestedBy']?['phone']}',
              ),
              style: const TextStyle(color: muted, fontSize: 12),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _review(request, approve: false),
                    icon: const Icon(Icons.close_rounded),
                    label: Text(l10n.adminReject),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _review(request, approve: true),
                    icon: const Icon(Icons.check_rounded),
                    label: Text(l10n.adminApprove),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _accountCard(Map account) {
    final l10n = context.l10n;
    final number = '${account['accountNumber'] ?? ''}';
    final active = account['active'] == true;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SurfaceCard(
        padding: const EdgeInsets.all(14),
        child: InkWell(
          onTap: () => _editAccount(account),
          child: Row(
            children: [
              paymentMethodMark(account['method']),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      paymentMethodName(account['method']),
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      number.isEmpty
                          ? l10n.adminAccountNotSet
                          : [
                              number,
                              if ('${account['accountName'] ?? ''}'.isNotEmpty)
                                '${account['accountName']}',
                            ].join(' · '),
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                    Text(
                      active ? l10n.adminAccountShown : l10n.adminAccountHidden,
                      style: TextStyle(
                        color: active ? green : muted,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.edit_outlined, color: muted, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editAccount(Map account) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _AccountEditor(account: account, state: widget.state),
    );
    if (saved == true && mounted) {
      await _load();
      if (mounted) showMessage(context, context.l10n.adminAccountSaved);
    }
  }

  Future<void> _editPlan(Map plan) async {
    final updated = await showDialog<bool>(
      context: context,
      builder: (_) => _PlanEditor(plan: plan, state: widget.state),
    );
    if (updated == true && mounted) await _load();
  }

  Future<void> _review(Map request, {required bool approve}) async {
    final l10n = context.l10n;
    // The dialog owns its text field, so nothing is disposed while it is still
    // sliding away.
    final note = await showDialog<String?>(
      context: context,
      builder: (_) => _ReviewNoteDialog(approve: approve),
    );
    if (note == null || !mounted) return;
    try {
      final action = approve ? 'approve' : 'reject';
      await widget.state.api.post(
        '/platform/payment-requests/${request['id']}/$action',
        {'reviewNote': note},
      );
      await _load();
      if (mounted)
        showMessage(
          context,
          approve ? l10n.adminPlanActivated : l10n.adminRequestRejected,
        );
    } catch (error) {
      if (mounted) showMessage(context, '$error', error: true);
    }
  }
}

class _PlanEditor extends StatefulWidget {
  const _PlanEditor({required this.plan, required this.state});
  final Map plan;
  final AppState state;
  @override
  State<_PlanEditor> createState() => _PlanEditorState();
}

class _PlanEditorState extends State<_PlanEditor> {
  late final TextEditingController _price;
  late final TextEditingController _currency;
  late final TextEditingController _instructions;
  late bool _active;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _price = TextEditingController(
      text: widget.plan['price']?.toString() ?? '',
    );
    _currency = TextEditingController(
      text: widget.plan['currency']?.toString() ?? 'ETB',
    );
    _instructions = TextEditingController(
      text: widget.plan['paymentInstructions']?.toString() ?? '',
    );
    _active = widget.plan['active'] == true;
  }

  @override
  void dispose() {
    _price.dispose();
    _currency.dispose();
    _instructions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.adminConfigureTitle('${widget.plan['durationMonths']}')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(labelText: l10n.adminPrice),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _currency,
              textCapitalization: TextCapitalization.characters,
              maxLength: 3,
              decoration: InputDecoration(labelText: l10n.adminCurrencyCode),
            ),
            TextField(
              controller: _instructions,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: l10n.adminPaymentInstructions,
              ),
            ),
            SwitchListTile(
              value: _active,
              onChanged: (value) => setState(() => _active = value),
              title: Text(l10n.adminMakeAvailable),
              contentPadding: EdgeInsets.zero,
            ),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Color(0xffa63f39))),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.adminSavePlan),
        ),
      ],
    );
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.state.api
          .patch('/platform/subscription-plans/${widget.plan['key']}', {
            'price': double.parse(_price.text.trim()),
            'currency': _currency.text.trim().toUpperCase(),
            'paymentInstructions': _instructions.text.trim(),
            'active': _active,
          });
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

/// Edits Koo's Telebirr or CBE account that owners pay into.
class _AccountEditor extends StatefulWidget {
  const _AccountEditor({required this.account, required this.state});
  final Map account;
  final AppState state;
  @override
  State<_AccountEditor> createState() => _AccountEditorState();
}

class _AccountEditorState extends State<_AccountEditor> {
  late final TextEditingController _number;
  late final TextEditingController _name;
  late bool _active;
  bool _saving = false;
  String? _error;

  bool get _telebirr => widget.account['method'] == 'telebirr';

  @override
  void initState() {
    super.initState();
    _number = TextEditingController(
      text: '${widget.account['accountNumber'] ?? ''}',
    );
    _name = TextEditingController(
      text: '${widget.account['accountName'] ?? ''}',
    );
    // A new account is meant to be shown; an existing one keeps its setting.
    _active = _number.text.isEmpty || widget.account['active'] == true;
  }

  @override
  void dispose() {
    _number.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(
        l10n.adminAccountTitle(paymentMethodName(widget.account['method'])),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const ValueKey('account-number'),
              controller: _number,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: _telebirr
                    ? l10n.adminAccountNumberTelebirr
                    : l10n.adminAccountNumberCbe,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const ValueKey('account-name'),
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(labelText: l10n.adminAccountName),
            ),
            SwitchListTile(
              value: _active,
              onChanged: (value) => setState(() => _active = value),
              title: Text(l10n.adminAccountShow),
              contentPadding: EdgeInsets.zero,
            ),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Color(0xffa63f39))),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.adminSaveAccount),
        ),
      ],
    );
  }

  Future<void> _save() async {
    final number = _number.text.trim();
    final name = _name.text.trim();
    if (_active && (number.isEmpty || name.isEmpty)) {
      setState(() => _error = context.l10n.adminAccountNeedsDetails);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.state.api
          .put('/platform/payment-accounts/${widget.account['method']}', {
            'accountNumber': number.isEmpty ? null : number,
            'accountName': name.isEmpty ? null : name,
            'active': _active,
          });
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

/// Asks for an optional note when approving or rejecting a payment request.
class _ReviewNoteDialog extends StatefulWidget {
  const _ReviewNoteDialog({required this.approve});
  final bool approve;

  @override
  State<_ReviewNoteDialog> createState() => _ReviewNoteDialogState();
}

class _ReviewNoteDialogState extends State<_ReviewNoteDialog> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final approve = widget.approve;
    return AlertDialog(
      title: Text(approve ? l10n.adminApproveTitle : l10n.adminRejectTitle),
      content: TextField(
        controller: _note,
        maxLines: 2,
        decoration: InputDecoration(labelText: l10n.adminReviewNote),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _note.text.trim()),
          child: Text(
            approve ? l10n.adminApprovePlan : l10n.adminRejectRequest,
          ),
        ),
      ],
    );
  }
}
