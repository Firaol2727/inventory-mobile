import 'package:flutter/material.dart';
import '../core/app_state.dart';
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
    setState(() { _loading = true; _error = null; });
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
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          PageHeader(
            title: 'Subscription',
            subtitle: '${shop?['name'] ?? 'Your shop'}',
            action: IconButton(onPressed: () => Navigator.maybePop(context), icon: const Icon(Icons.arrow_back_rounded)),
          ),
          Expanded(child: RefreshIndicator(
            onRefresh: _load,
            child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 28), children: [
              if (_loading && _subscription.isEmpty)
                const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
              else ...[
                if (_error != null) SurfaceCard(child: Text(_error!, style: const TextStyle(color: Color(0xffa63f39)))),
                _currentPlanCard(),
                const SizedBox(height: 20),
                const SectionTitle('Choose a plan'),
                const SizedBox(height: 10),
                if (_plans.isEmpty)
                  const SurfaceCard(child: EmptyState(
                    title: 'Plans are being configured',
                    message: 'The platform admin will publish prices and payment instructions here.',
                    icon: Icons.workspace_premium_outlined,
                  ))
                else ..._plans.map((raw) => _planCard(raw as Map)),
                const SizedBox(height: 20),
                const SectionTitle('Payment requests'),
                const SizedBox(height: 10),
                if (_requests.isEmpty)
                  const SurfaceCard(child: Text('No payment requests yet.', style: TextStyle(color: muted)))
                else ..._requests.map((raw) => _requestCard(raw as Map)),
                const SizedBox(height: 12),
                const Text(
                  'Only submit the payer name, bank or mobile-money provider, and transaction reference. Never enter a PIN, password, card number, or banking login.',
                  style: TextStyle(color: muted, fontSize: 12, height: 1.4),
                ),
              ],
            ]),
          )),
        ]),
      ),
    );
  }

  Widget _currentPlanCard() {
    final status = '${_subscription['status'] ?? 'loading'}';
    final days = _subscription['daysRemaining'];
    final periodEnd = DateTime.tryParse('${_subscription['currentPeriodEndsAt'] ?? ''}');
    final detail = status == 'trialing' && days is num
        ? (days == 0 ? 'Trial has ended' : '${days.toInt()} days left in your trial')
        : status == 'active' && periodEnd != null
        ? 'Paid through ${dateLabel(periodEnd.toIso8601String())}'
        : status == 'active' ? 'Active' : status == 'expired' ? 'Expired' : status;
    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Row(children: [
        const CircleAvatar(backgroundColor: Color(0xffdcefeb), child: Icon(Icons.workspace_premium_rounded, color: green)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${_subscription['planName'] ?? 'Current plan'}', style: const TextStyle(color: ink, fontWeight: FontWeight.w800)),
          Text(detail, style: const TextStyle(color: muted, fontSize: 12)),
        ])),
        Text(status.toUpperCase(), style: const TextStyle(color: green, fontWeight: FontWeight.w800, fontSize: 11)),
      ]),
    );
  }

  Widget _planCard(Map plan) {
    final months = asNum(plan['durationMonths']).toInt();
    final price = asDouble(plan['price']);
    final currency = '${plan['currency'] ?? ''}';
    final instructions = '${plan['paymentInstructions'] ?? ''}';
    final hasPending = _requests.any((raw) => (raw as Map)['status'] == 'pending');
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: SurfaceCard(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text('$months month${months == 1 ? '' : 's'}', style: const TextStyle(color: ink, fontWeight: FontWeight.w800, fontSize: 16))),
          Text('$currency ${price.toStringAsFixed(2)}', style: const TextStyle(color: green, fontWeight: FontWeight.w800)),
        ]),
        if (instructions.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(instructions, style: const TextStyle(color: muted, fontSize: 12, height: 1.4)),
        ],
        const SizedBox(height: 12),
        SizedBox(width: double.infinity, child: OutlinedButton.icon(
          onPressed: hasPending ? null : () => _submitPayment(plan),
          icon: const Icon(Icons.receipt_long_outlined),
          label: Text(hasPending ? 'Request awaiting review' : 'I have paid'),
        )),
      ])),
    );
  }

  Widget _requestCard(Map request) {
    final status = '${request['status'] ?? 'pending'}';
    final months = RegExp(r'^month_(\d+)$').firstMatch('${request['planKey']}')?.group(1) ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SurfaceCard(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text('$months month plan · ${request['currency']} ${asDouble(request['amount']).toStringAsFixed(2)}', style: const TextStyle(color: ink, fontWeight: FontWeight.w700))),
          Text(status.toUpperCase(), style: TextStyle(color: status == 'approved' ? green : status == 'rejected' ? const Color(0xffa63f39) : const Color(0xffac6a1b), fontWeight: FontWeight.w800, fontSize: 11)),
        ]),
        const SizedBox(height: 5),
        Text('Transaction: ${request['transactionNumber']}', style: const TextStyle(color: muted, fontSize: 12)),
        if ('${request['reviewNote'] ?? ''}'.isNotEmpty) Text('Note: ${request['reviewNote']}', style: const TextStyle(color: muted, fontSize: 12)),
      ])),
    );
  }

  Future<void> _submitPayment(Map plan) async {
    final submitted = await showDialog<bool>(
      context: context,
      builder: (_) => _PaymentRequestDialog(state: widget.state, plan: plan),
    );
    if (submitted == true && mounted) {
      await _load();
      if (mounted) showMessage(context, 'Payment request sent for review');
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
  void dispose() { _payer.dispose(); _provider.dispose(); _transaction.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Submit payment'),
    content: SingleChildScrollView(child: Form(key: _form, child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text('Plan total: ${widget.plan['currency']} ${asDouble(widget.plan['price']).toStringAsFixed(2)}', style: const TextStyle(color: ink, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      TextFormField(controller: _payer, decoration: const InputDecoration(labelText: 'Payer name'), validator: _required),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(
        initialValue: _channel,
        decoration: const InputDecoration(labelText: 'Payment channel'),
        items: const [
          DropdownMenuItem(value: 'bank_transfer', child: Text('Bank transfer')),
          DropdownMenuItem(value: 'mobile_money', child: Text('Mobile money')),
          DropdownMenuItem(value: 'other', child: Text('Other')),
        ],
        onChanged: (value) { if (value != null) setState(() => _channel = value); },
      ),
      const SizedBox(height: 10),
      TextFormField(controller: _provider, decoration: const InputDecoration(labelText: 'Bank or provider name'), validator: _required),
      const SizedBox(height: 10),
      TextFormField(controller: _transaction, decoration: const InputDecoration(labelText: 'Transaction number / reference'), validator: _required),
      if (_error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(_error!, style: const TextStyle(color: Color(0xffa63f39)))),
      const SizedBox(height: 8),
      const Text('Do not enter a bank password, PIN, or card details.', style: TextStyle(color: muted, fontSize: 12)),
    ]))),
    actions: [
      TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: _saving ? null : _submit, child: _saving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Send for review')),
    ],
  );

  String? _required(String? value) => (value ?? '').trim().isEmpty ? 'Required' : null;

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() { _saving = true; _error = null; });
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
