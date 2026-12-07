import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../l10n/l10n.dart';
import '../widgets/common.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key, required this.state});
  final AppState state;

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  Map<String, dynamic> _subscription = {};
  List<dynamic> _plans = [];
  List<dynamic> _requests = [];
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
        widget.state.api.get('/shops/me/subscription'),
        widget.state.api.get('/shops/plans'),
        widget.state.api.get('/shops/me/payment-requests'),
      ]);
      if (!mounted) return;
      setState(() {
        _subscription = Map<String, dynamic>.from(results[0] as Map);
        _plans = List<dynamic>.from(results[1] as List);
        _requests = List<dynamic>.from(results[2] as List);
      });
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shop = _subscription['shop'] as Map?;
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(
              title: l10n.subscriptionTitle,
              subtitle: '${shop?['name'] ?? l10n.subscriptionYourShop}',
              action: IconButton(
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                  children: [
                    if (_loading && _subscription.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else ...[
                      if (_error != null)
                        SurfaceCard(
                          child: Text(
                            _error!,
                            style: const TextStyle(color: Color(0xffa63f39)),
                          ),
                        ),
                      _currentPlanCard(),
                      const SizedBox(height: 20),
                      SectionTitle(l10n.subscriptionChoosePlan),
                      const SizedBox(height: 10),
                      if (_plans.isEmpty)
                        SurfaceCard(
                          child: EmptyState(
                            title: l10n.subscriptionPlansConfiguring,
                            message: l10n.subscriptionPlansConfiguringMessage,
                            icon: Icons.workspace_premium_outlined,
                          ),
                        )
                      else
                        ..._plans.map((raw) => _planCard(raw as Map)),
                      const SizedBox(height: 20),
                      SectionTitle(l10n.subscriptionPaymentRequests),
                      const SizedBox(height: 10),
                      if (_requests.isEmpty)
                        SurfaceCard(
                          child: Text(
                            l10n.subscriptionNoRequests,
                            style: const TextStyle(color: muted),
                          ),
                        )
                      else
                        ..._requests.map((raw) => _requestCard(raw as Map)),
                      const SizedBox(height: 12),
                      Text(
                        l10n.subscriptionSafetyNote,
                        style: const TextStyle(
                          color: muted,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(String status) {
    final l10n = context.l10n;
    return switch (status) {
      'trialing' => l10n.subscriptionStatusTrialing,
      'active' => l10n.subscriptionStatusActive,
      'expired' => l10n.subscriptionStatusExpired,
      'past_due' => l10n.subscriptionStatusPastDue,
      'canceled' => l10n.subscriptionStatusCanceled,
      'loading' => l10n.loading,
      _ => status,
    };
  }

  Widget _currentPlanCard() {
    final l10n = context.l10n;
    final status = '${_subscription['status'] ?? 'loading'}';
    final days = _subscription['daysRemaining'];
    final periodEnd = DateTime.tryParse(
      '${_subscription['currentPeriodEndsAt'] ?? ''}',
    );
    final detail = status == 'trialing' && days is num
        ? (days == 0
              ? l10n.subscriptionTrialEnded
              : l10n.subscriptionTrialDaysLeft(days.toInt()))
        : status == 'active' && periodEnd != null
        ? l10n.subscriptionPaidThrough(dateLabel(periodEnd.toIso8601String()))
        : _statusLabel(status);
    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xffdcefeb),
            child: Icon(Icons.workspace_premium_rounded, color: green),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_subscription['planName'] ?? l10n.subscriptionCurrentPlan}',
                  style: const TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w800,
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
            _statusLabel(status).toUpperCase(),
            style: const TextStyle(
              color: green,
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _planCard(Map plan) {
    final months = asNum(plan['durationMonths']).toInt();
    final price = asDouble(plan['price']);
    final currency = '${plan['currency'] ?? ''}';
    final instructions = '${plan['paymentInstructions'] ?? ''}';
    final hasPending = _requests.any(
      (raw) => (raw as Map)['status'] == 'pending',
    );
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: SurfaceCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.subscriptionPlanMonths(months),
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
                Text(
                  '$currency ${price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: green,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            if (instructions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                instructions,
                style: const TextStyle(color: muted, fontSize: 12, height: 1.4),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: hasPending ? null : () => _submitPayment(plan),
                icon: const Icon(Icons.receipt_long_outlined),
                label: Text(
                  hasPending
                      ? l10n.subscriptionAwaitingReview
                      : l10n.subscriptionIHavePaid,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _requestCard(Map request) {
    final status = '${request['status'] ?? 'pending'}';
    final months =
        RegExp(
          r'^month_(\d+)$',
        ).firstMatch('${request['planKey']}')?.group(1) ??
        '';
    final l10n = context.l10n;
    final statusLabel = switch (status) {
      'pending' => l10n.subscriptionRequestPending,
      'approved' => l10n.subscriptionRequestApproved,
      'rejected' => l10n.subscriptionRequestRejected,
      _ => status,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SurfaceCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.subscriptionRequestTitle(
                      months,
                      '${request['currency']} ${asDouble(request['amount']).toStringAsFixed(2)}',
                    ),
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  statusLabel.toUpperCase(),
                  style: TextStyle(
                    color: status == 'approved'
                        ? green
                        : status == 'rejected'
                        ? const Color(0xffa63f39)
                        : const Color(0xffac6a1b),
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              l10n.subscriptionTransaction('${request['transactionNumber']}'),
              style: const TextStyle(color: muted, fontSize: 12),
            ),
            if ('${request['reviewNote'] ?? ''}'.isNotEmpty)
              Text(
                l10n.subscriptionNote('${request['reviewNote']}'),
                style: const TextStyle(color: muted, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitPayment(Map plan) async {
    final submitted = await showDialog<bool>(
      context: context,
      builder: (_) => _PaymentRequestDialog(state: widget.state, plan: plan),
    );
    if (submitted == true && mounted) {
      await _load();
      if (mounted) showMessage(context, context.l10n.subscriptionRequestSent);
    }
  }
}

class _PaymentRequestDialog extends StatefulWidget {
  const _PaymentRequestDialog({required this.state, required this.plan});
  final AppState state;
  final Map plan;
  @override
  State<_PaymentRequestDialog> createState() => _PaymentRequestDialogState();
}

class _PaymentRequestDialogState extends State<_PaymentRequestDialog> {
  final _form = GlobalKey<FormState>();
  final _payer = TextEditingController();
  final _provider = TextEditingController();
  final _transaction = TextEditingController();
  String _channel = 'bank_transfer';
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _payer.dispose();
    _provider.dispose();
    _transaction.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.subscriptionSubmitPayment),
      content: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.subscriptionPlanTotal(
                  '${widget.plan['currency']} ${asDouble(widget.plan['price']).toStringAsFixed(2)}',
                ),
                style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _payer,
                decoration: InputDecoration(
                  labelText: l10n.subscriptionPayerName,
                ),
                validator: _required,
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _channel,
                decoration: InputDecoration(
                  labelText: l10n.subscriptionPaymentChannel,
                ),
                items: [
                  DropdownMenuItem(
                    value: 'bank_transfer',
                    child: Text(l10n.subscriptionChannelBank),
                  ),
                  DropdownMenuItem(
                    value: 'mobile_money',
                    child: Text(l10n.subscriptionChannelMobileMoney),
                  ),
                  DropdownMenuItem(
                    value: 'other',
                    child: Text(l10n.subscriptionChannelOther),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _channel = value);
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _provider,
                decoration: InputDecoration(
                  labelText: l10n.subscriptionProviderName,
                ),
                validator: _required,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _transaction,
                decoration: InputDecoration(
                  labelText: l10n.subscriptionTransactionNumber,
                ),
                validator: _required,
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Color(0xffa63f39)),
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                l10n.subscriptionNoSecrets,
                style: const TextStyle(color: muted, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.subscriptionSendForReview),
        ),
      ],
    );
  }

  String? _required(String? value) =>
      (value ?? '').trim().isEmpty ? context.l10n.subscriptionRequired : null;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.state.api.post('/shops/me/payment-requests', {
        'planKey': widget.plan['key'],
        'payerName': _payer.text.trim(),
        'paymentChannel': _channel,
        'bankOrProvider': _provider.text.trim(),
        'transactionNumber': _transaction.text.trim(),
      });
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
