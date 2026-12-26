import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/app_state.dart';
import '../l10n/l10n.dart';
import '../widgets/common.dart';

/// Lists stock transfers between shops owned by the current user and lets the
/// owner create a new transfer from the active shop to another shop.
class TransfersScreen extends StatefulWidget {
  const TransfersScreen({super.key, required this.state});
  final AppState state;

  @override
  State<TransfersScreen> createState() => _TransfersScreenState();
}

class _TransfersScreenState extends State<TransfersScreen> {
  List<Map<String, dynamic>>? _transfers;
  String? _error;
  bool _loading = false;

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
      final rows = await widget.state.loadTransfers();
      if (!mounted) return;
      setState(() => _transfers = rows);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openTransferForm() async {
    final l10n = context.l10n;
    if (widget.state.transferTargetShops.isEmpty) {
      showMessage(context, l10n.transfersNeedTwoShops, error: true);
      return;
    }
    final hasStock = widget.state.products.any(
      (raw) => asNum((raw as Map)['quantity']) > 0,
    );
    if (!hasStock) {
      showMessage(context, l10n.transfersNoStock, error: true);
      return;
    }
    final transferred = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TransferFormSheet(
        state: widget.state,
        parentContext: context,
      ),
    );
    if (transferred == true && mounted) {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = _transfers ?? const [];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.transfersTitle)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openTransferForm,
        icon: const Icon(Icons.swap_horiz_rounded),
        label: Text(l10n.transfersNew),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading && _transfers == null
            ? const Center(child: CircularProgressIndicator())
            : _error != null && _transfers == null
            ? ListView(
                children: [
                  const SizedBox(height: 70),
                  EmptyState(
                    title: l10n.transfersTitle,
                    message: _error!,
                    icon: Icons.error_outline_rounded,
                  ),
                ],
              )
            : rows.isEmpty
            ? ListView(
                children: [
                  const SizedBox(height: 70),
                  EmptyState(
                    title: l10n.transfersEmptyTitle,
                    message: widget.state.transferTargetShops.isEmpty
                        ? l10n.transfersNeedTwoShops
                        : l10n.transfersEmptyMessage,
                    icon: Icons.swap_horiz_rounded,
                  ),
                ],
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
                itemCount: rows.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) => _TransferCard(row: rows[index]),
              ),
      ),
    );
  }
}

class _TransferCard extends StatelessWidget {
  const _TransferCard({required this.row});
  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final outgoing = row['direction'] == 'OUT';
    final otherShop =
        (outgoing ? row['toShop'] as Map? : row['fromShop'] as Map?)?['name'];
    final items = row['items'] as List? ?? const [];
    final notes = '${row['notes'] ?? ''}'.trim();
    final person = '${row['transferredBy'] ?? ''}'.trim();
    return SurfaceCard(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: outgoing
                    ? const Color(0xfffff0e2)
                    : const Color(0xffe7f3eb),
                child: Icon(
                  outgoing
                      ? Icons.north_east_rounded
                      : Icons.south_west_rounded,
                  color: outgoing ? const Color(0xffaa641e) : green,
                  size: 19,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      outgoing
                          ? l10n.transfersSentTo('${otherShop ?? '—'}')
                          : l10n.transfersReceivedFrom('${otherShop ?? '—'}'),
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${l10n.transfersBy(person.isEmpty ? '—' : person, dateLabel(row['createdAt']))} · ${row['referenceNumber'] ?? ''}',
                      style: const TextStyle(color: muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(notes, style: const TextStyle(color: muted, fontSize: 12)),
          ],
          if (items.isNotEmpty) ...[
            const Divider(height: 20, color: line),
            for (final raw in items) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${(raw as Map)['productName']} (${raw['sku']})',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      '× ${raw['quantity']}',
                      style: const TextStyle(
                        color: green,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _TransferFormSheet extends StatefulWidget {
  const _TransferFormSheet({
    required this.state,
    required this.parentContext,
  });
  final AppState state;
  final BuildContext parentContext;

  @override
  State<_TransferFormSheet> createState() => _TransferFormSheetState();
}

class _TransferFormSheetState extends State<_TransferFormSheet> {
  final _search = TextEditingController();
  final _notes = TextEditingController();
  final Map<String, int> _counts = {};
  late String _toShopId;

  @override
  void initState() {
    super.initState();
    _toShopId = '${widget.state.transferTargetShops.first['id']}';
  }

  @override
  void dispose() {
    _search.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final targets = widget.state.transferTargetShops;
    final available = widget.state.products
        .whereType<Map>()
        .where((p) => asNum(p['quantity']) > 0)
        .toList();
    final query = _search.text.trim().toLowerCase();
    final visible = available.where((p) {
      if (query.isEmpty) return true;
      return '${p['name']} ${p['sku']}'.toLowerCase().contains(query);
    }).toList();
    final totalUnits = _counts.values.fold<int>(0, (sum, n) => sum + n);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .92,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xfff7f8f7),
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              15,
              20,
              MediaQuery.viewInsetsOf(context).bottom + 22,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 39,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xffd6dcda),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.transfersNew,
                  style: const TextStyle(
                    fontSize: 22,
                    color: ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _toShopId,
                  decoration: InputDecoration(labelText: l10n.transfersToShop),
                  items: [
                    for (final shop in targets)
                      DropdownMenuItem(
                        value: '${shop['id']}',
                        child: Text('${shop['name']}'),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _toShopId = value);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _notes,
                  decoration: InputDecoration(
                    labelText: l10n.transfersNotesLabel,
                    hintText: l10n.transfersNotesHint,
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  l10n.transfersSelectProducts,
                  style: const TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: l10n.transfersSearchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                for (final product in visible) ...[
                  Builder(
                    builder: (context) {
                      final id = '${product['id']}';
                      final stock = asNum(product['quantity']).toInt();
                      final count = _counts[id] ?? 0;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${product['name']}',
                                    style: const TextStyle(
                                      color: ink,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '${product['sku']} · ${l10n.transfersAvailable(stock)}',
                                    style: const TextStyle(
                                      color: muted,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: count == 0
                                  ? null
                                  : () => setState(() {
                                      if (count == 1) {
                                        _counts.remove(id);
                                      } else {
                                        _counts[id] = count - 1;
                                      }
                                    }),
                              icon: const Icon(
                                Icons.remove_circle_outline_rounded,
                              ),
                            ),
                            Text(
                              '$count',
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            IconButton(
                              onPressed: count >= stock
                                  ? null
                                  : () => setState(() => _counts[id] = count + 1),
                              icon: const Icon(
                                Icons.add_circle_rounded,
                                color: green,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
                const SizedBox(height: 14),
                PrimaryButton(
                  label: l10n.transfersSubmit(totalUnits),
                  icon: Icons.swap_horiz_rounded,
                  onPressed: totalUnits == 0
                      ? null
                      : () async {
                          final items = [
                            for (final entry in _counts.entries)
                              if (entry.value > 0)
                                {
                                  'productId': entry.key,
                                  'quantity': entry.value,
                                },
                          ];
                          final toShopId = _toShopId;
                          final notes = _notes.text.trim();
                          FocusScope.of(context).unfocus();
                          Navigator.pop(context, true);
                          await performAction(
                            widget.parentContext,
                            widget.state,
                            () => widget.state.transferProducts(
                              toShopId: toShopId,
                              items: items,
                              notes: notes,
                            ),
                            success: l10n.transfersDone,
                          );
                        },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
