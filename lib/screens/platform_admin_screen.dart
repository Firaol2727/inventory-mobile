import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../widgets/common.dart';

class PlatformAdminScreen extends StatefulWidget {
  const PlatformAdminScreen({super.key, required this.state});
  final AppState state;

  @override
  State<PlatformAdminScreen> createState() => _PlatformAdminScreenState();
}

class _PlatformAdminScreenState extends State<PlatformAdminScreen> {
  List<dynamic> _plans = [];
  List<dynamic> _requests = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final results = await Future.wait([
        widget.state.api.get('/platform/subscription-plans'),
        widget.state.api.get('/platform/payment-requests', query: {'status': 'pending'}),
      ]);
      if (!mounted) return;
      setState(() {
        _plans = List<dynamic>.from(results[0] as List);
        _requests = List<dynamic>.from(results[1] as List);
      });
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(children: [
    PageHeader(
      title: 'Subscription review',
      subtitle: 'Plans and manual payment approvals',
      action: IconButton(onPressed: widget.state.signOut, tooltip: 'Sign out', icon: const Icon(Icons.logout_rounded)),
    ),
    Expanded(child: RefreshIndicator(
      onRefresh: _load,
      child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 28), children: [
        if (_error != null) SurfaceCard(child: Text(_error!, style: const TextStyle(color: Color(0xffa63f39)))),
        const SectionTitle('Plan prices and payment instructions'),
        const SizedBox(height: 10),
        if (_plans.isEmpty && _loading) const Center(child: CircularProgressIndicator()),
        ..._plans.map((raw) => _planCard(raw as Map)),
        const SizedBox(height: 18),
        SectionTitle('Pending payment requests', trailing: Text('${_requests.length}', style: const TextStyle(color: muted))),
        const SizedBox(height: 10),
        if (_requests.isEmpty)
          const SurfaceCard(child: Text('No payment requests are waiting for review.', style: TextStyle(color: muted)))
        else
          ..._requests.map((raw) => _paymentCard(raw as Map)),
      ]),
    )),
  ]);

  Widget _planCard(Map plan) {
    final months = asNum(plan['durationMonths']).toInt();
    final price = plan['price'] == null ? 'Not set' : '${plan['currency']} ${asDouble(plan['price']).toStringAsFixed(2)}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SurfaceCard(padding: const EdgeInsets.all(14), child: Row(children: [
        const CircleAvatar(backgroundColor: Color(0xffe7eef8), child: Icon(Icons.sell_outlined, color: green)),
        const SizedBox(width: 11),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('$months month${months == 1 ? '' : 's'} · $price', style: const TextStyle(color: ink, fontWeight: FontWeight.w700)),
          Text(plan['active'] == true ? 'Available to customers' : 'Hidden until configured and activated', style: const TextStyle(color: muted, fontSize: 11)),
        ])),
        IconButton(onPressed: () => _editPlan(plan), tooltip: 'Edit plan', icon: const Icon(Icons.edit_outlined, color: green)),
      ])),
    );
  }

  Widget _paymentCard(Map request) {
    final months = asNum(request['durationMonths']).toInt();
    final payer = '${request['payerName']} · ${request['paymentChannel']}'.replaceAll('_', ' ');
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: SurfaceCard(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${request['shopName']} · $months month${months == 1 ? '' : 's'}', style: const TextStyle(color: ink, fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        Text('${request['currency']} ${asDouble(request['amount']).toStringAsFixed(2)} · $payer', style: const TextStyle(color: muted, fontSize: 12)),
        Text('Bank/provider: ${request['bankOrProvider'] ?? '—'} · Transaction: ${request['transactionNumber']}', style: const TextStyle(color: muted, fontSize: 12)),
        Text('Owner: ${request['requestedBy']?['fullName'] ?? request['requestedBy']?['email'] ?? request['requestedBy']?['phone']}', style: const TextStyle(color: muted, fontSize: 12)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: () => _review(request, approve: false), icon: const Icon(Icons.close_rounded), label: const Text('Reject'))),
          const SizedBox(width: 10),
          Expanded(child: FilledButton.icon(onPressed: () => _review(request, approve: true), icon: const Icon(Icons.check_rounded), label: const Text('Approve'))),
        ]),
      ])),
    );
  }

  Future<void> _editPlan(Map plan) async {
    final updated = await showDialog<bool>(context: context, builder: (_) => _PlanEditor(plan: plan, state: widget.state));
    if (updated == true && mounted) await _load();
  }

  Future<void> _review(Map request, {required bool approve}) async {
    final noteController = TextEditingController();
    final note = await showDialog<String?>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(approve ? 'Approve payment?' : 'Reject payment?'),
        content: TextField(controller: noteController, maxLines: 2, decoration: const InputDecoration(labelText: 'Review note (optional)')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, noteController.text.trim()), child: Text(approve ? 'Approve plan' : 'Reject request')),
        ],
      ),
    );
    noteController.dispose();
    if (note == null || !mounted) return;
    try {
      final action = approve ? 'approve' : 'reject';
      await widget.state.api.post('/platform/payment-requests/${request['id']}/$action', {'reviewNote': note});
      await _load();
      if (mounted) showMessage(context, approve ? 'Plan activated' : 'Payment request rejected');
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
    _price = TextEditingController(text: widget.plan['price']?.toString() ?? '');
    _currency = TextEditingController(text: widget.plan['currency']?.toString() ?? 'ETB');
    _instructions = TextEditingController(text: widget.plan['paymentInstructions']?.toString() ?? '');
    _active = widget.plan['active'] == true;
  }

  @override
  void dispose() { _price.dispose(); _currency.dispose(); _instructions.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('Configure ${widget.plan['durationMonths']} month plan'),
    content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
      TextField(controller: _price, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Price')),
      const SizedBox(height: 10),
      TextField(controller: _currency, textCapitalization: TextCapitalization.characters, maxLength: 3, decoration: const InputDecoration(labelText: 'Currency code')),
      TextField(controller: _instructions, maxLines: 4, decoration: const InputDecoration(labelText: 'Payment instructions')),
      SwitchListTile(value: _active, onChanged: (value) => setState(() => _active = value), title: const Text('Make available to customers'), contentPadding: EdgeInsets.zero),
      if (_error != null) Text(_error!, style: const TextStyle(color: Color(0xffa63f39))),
    ])),
    actions: [
      TextButton(onPressed: _saving ? null : () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: _saving ? null : _save, child: _saving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Save plan')),
    ],
  );

  Future<void> _save() async {
    setState(() { _saving = true; _error = null; });
    try {
      await widget.state.api.patch('/platform/subscription-plans/${widget.plan['key']}', {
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
