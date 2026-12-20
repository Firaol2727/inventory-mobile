import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/app_state.dart';
import '../l10n/l10n.dart';
import '../widgets/app_date_picker.dart';
import '../widgets/common.dart';

/// Quick periods offered above the purchase and expense lists.
enum RecordsPeriod { today, last7Days, thisMonth, lastMonth, custom }

/// First and last day (both included) of a quick [period], counted from [today].
DateTimeRange recordsRange(RecordsPeriod period, DateTime today) {
  final day = DateUtils.dateOnly(today);
  return switch (period) {
    RecordsPeriod.today => DateTimeRange(start: day, end: day),
    RecordsPeriod.last7Days => DateTimeRange(
      start: DateUtils.addDaysToDate(day, -6),
      end: day,
    ),
    // Months follow the calendar on screen: Ethiopian months in Amharic and
    // Afaan Oromo, Gregorian months in English.
    RecordsPeriod.lastMonth => DateTimeRange(
      start: previousMonthStartOf(day),
      end: DateUtils.addDaysToDate(monthStartOf(day), -1),
    ),
    RecordsPeriod.thisMonth || RecordsPeriod.custom => DateTimeRange(
      start: monthStartOf(day),
      end: day,
    ),
  };
}

/// Every purchase (stock received) in a chosen period, with its total.
class PurchasesScreen extends StatelessWidget {
  const PurchasesScreen({super.key, required this.state, this.today});
  final AppState state;

  /// For tests; defaults to now.
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _RecordsPage(
      title: l10n.purchasesTitle,
      today: today,
      load: state.loadPurchases,
      emptyTitle: l10n.purchasesEmpty,
      emptyMessage: l10n.moreNoPurchasesMessage,
      emptyIcon: Icons.local_shipping_outlined,
      summary: (context, rows) => _PurchasesSummary(rows: rows),
      item: (context, row) => _PurchaseTile(purchase: row),
    );
  }
}

/// Every expense in a chosen period, with the total and a split by category.
class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key, required this.state, this.today});
  final AppState state;

  /// For tests; defaults to now.
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _RecordsPage(
      title: l10n.expensesTitle,
      today: today,
      load: state.loadExpenses,
      emptyTitle: l10n.expensesEmpty,
      emptyMessage: l10n.moreNoExpensesMessage,
      emptyIcon: Icons.receipt_outlined,
      summary: (context, rows) => _ExpensesSummary(rows: rows),
      item: (context, row) => _ExpenseTile(expense: row),
    );
  }
}

typedef _Loader =
    Future<List<Map<String, dynamic>>> Function(DateTime from, DateTime to);
typedef _RowsBuilder =
    Widget Function(BuildContext context, List<Map<String, dynamic>> rows);
typedef _RowBuilder =
    Widget Function(BuildContext context, Map<String, dynamic> row);

class _RecordsPage extends StatefulWidget {
  const _RecordsPage({
    required this.title,
    required this.today,
    required this.load,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.emptyIcon,
    required this.summary,
    required this.item,
  });
  final String title, emptyTitle, emptyMessage;
  final DateTime? today;
  final _Loader load;
  final IconData emptyIcon;
  final _RowsBuilder summary;
  final _RowBuilder item;

  @override
  State<_RecordsPage> createState() => _RecordsPageState();
}

class _RecordsPageState extends State<_RecordsPage> {
  late final DateTime _today;
  RecordsPeriod _period = RecordsPeriod.thisMonth;
  late DateTimeRange _range;
  List<Map<String, dynamic>>? _rows;
  String? _error;
  bool _loading = false;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _today = DateUtils.dateOnly(widget.today ?? DateTime.now());
    _range = recordsRange(_period, _today);
    _load();
  }

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await widget.load(_range.start, _range.end);
      if (!mounted || request != _request) return;
      setState(() => _rows = rows);
    } on ApiException catch (e) {
      if (mounted && request == _request) setState(() => _error = e.message);
    } catch (e) {
      if (mounted && request == _request) setState(() => _error = '$e');
    } finally {
      if (mounted && request == _request) setState(() => _loading = false);
    }
  }

  void _choose(RecordsPeriod period) {
    if (period == RecordsPeriod.custom) {
      _pickDates();
      return;
    }
    setState(() {
      _period = period;
      _range = recordsRange(period, _today);
    });
    _load();
  }

  Future<void> _pickDates() async {
    final picked = await pickDateRange(
      context,
      initial: _range,
      first: DateTime(_today.year - 5),
      last: _today,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _period = RecordsPeriod.custom;
      _range = DateTimeRange(
        start: DateUtils.dateOnly(picked.start),
        end: DateUtils.dateOnly(picked.end),
      );
    });
    _load();
  }

  String _rangeLabel() {
    final start = _range.start, end = _range.end;
    if (DateUtils.isSameDay(start, end)) return formatDay(start);
    // Leave the year off the first day when both days are in the same year,
    // counted in the calendar on screen.
    final sameYear = calendarParts(start).year == calendarParts(end).year;
    return '${formatDay(start, year: !sameYear)} – ${formatDay(end)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = _rows;
    final periods = [
      (RecordsPeriod.today, l10n.recordsToday),
      (RecordsPeriod.last7Days, l10n.recordsLast7Days),
      (RecordsPeriod.thisMonth, l10n.recordsThisMonth),
      (RecordsPeriod.lastMonth, l10n.recordsLastMonth),
      (RecordsPeriod.custom, l10n.recordsPickDates),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final (period, label) in periods)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          key: ValueKey('records-${period.name}'),
                          label: Text(label),
                          avatar: period == RecordsPeriod.custom
                              ? const Icon(Icons.date_range_rounded, size: 18)
                              : null,
                          selected: _period == period,
                          onSelected: (_) => _choose(period),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              InkWell(
                key: const ValueKey('records-range'),
                onTap: _pickDates,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        color: green,
                        size: 17,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _rangeLabel(),
                          style: const TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      if (_loading)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              if (_error != null)
                SurfaceCard(
                  color: const Color(0xffffefed),
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _error!,
                        style: const TextStyle(
                          color: Color(0xffa63f39),
                          height: 1.4,
                        ),
                      ),
                      TextButton(onPressed: _load, child: Text(l10n.retry)),
                    ],
                  ),
                )
              else if (rows == null)
                const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
                widget.summary(context, rows),
                const SizedBox(height: 14),
                if (rows.isEmpty)
                  SurfaceCard(
                    padding: const EdgeInsets.all(4),
                    child: EmptyState(
                      title: widget.emptyTitle,
                      message: widget.emptyMessage,
                      icon: widget.emptyIcon,
                    ),
                  )
                else ...[
                  for (final row in rows)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: widget.item(context, row),
                    ),
                  if (rows.length >= AppState.recordListLimit)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        l10n.recordsLimitNote(rows.length),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: muted, fontSize: 12),
                      ),
                    ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({
    required this.label,
    required this.amount,
    required this.count,
    this.children = const [],
  });
  final String label, count;
  final double amount;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: muted, fontSize: 13)),
        const SizedBox(height: 4),
        Text(
          money(amount),
          key: const ValueKey('records-total'),
          style: const TextStyle(
            color: ink,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(count, style: const TextStyle(color: muted, fontSize: 13)),
        ...children,
      ],
    ),
  );
}

bool _voided(Map<String, dynamic> purchase) =>
    '${purchase['status']}' == 'VOIDED';

class _PurchasesSummary extends StatelessWidget {
  const _PurchasesSummary({required this.rows});
  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final counted = rows.where((row) => !_voided(row)).toList();
    final total = counted.fold<double>(
      0,
      (sum, row) => sum + asDouble(row['totalAmount']),
    );
    return _TotalCard(
      label: l10n.purchasesTotal,
      amount: total,
      count: l10n.purchasesCount(counted.length),
      children: [
        if (counted.length != rows.length) ...[
          const SizedBox(height: 8),
          Text(
            l10n.recordsVoidedNote,
            style: const TextStyle(color: muted, fontSize: 12),
          ),
        ],
      ],
    );
  }
}

class _PurchaseTile extends StatefulWidget {
  const _PurchaseTile({required this.purchase});
  final Map<String, dynamic> purchase;

  @override
  State<_PurchaseTile> createState() => _PurchaseTileState();
}

class _PurchaseTileState extends State<_PurchaseTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = widget.purchase;
    final items = (p['items'] as List? ?? []).cast<Map>();
    final voided = _voided(p);
    final supplier = '${p['supplier'] ?? ''}'.trim();
    final by = '${p['receivedBy'] ?? ''}'.trim();
    final notes = '${p['notes'] ?? ''}'.trim();
    final strike = voided ? TextDecoration.lineThrough : null;
    return InkWell(
      onTap: () => setState(() => _open = !_open),
      borderRadius: BorderRadius.circular(19),
      child: SurfaceCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xfffff1df),
                  child: Icon(
                    Icons.inventory_2_outlined,
                    color: Color(0xffac6a1b),
                    size: 19,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        supplier.isEmpty ? l10n.purchasesNoSupplier : supplier,
                        style: TextStyle(
                          color: voided ? muted : ink,
                          fontWeight: FontWeight.w700,
                          decoration: strike,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${l10n.purchaseProducts(items.length)} · ${dateLabel(p['createdAt'])}',
                        style: const TextStyle(color: muted, fontSize: 12),
                      ),
                      if (by.isNotEmpty)
                        Text(
                          l10n.recordsBy(by),
                          style: const TextStyle(color: muted, fontSize: 12),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      money(p['totalAmount']),
                      style: TextStyle(
                        color: voided ? muted : ink,
                        fontWeight: FontWeight.w700,
                        decoration: strike,
                      ),
                    ),
                    if (voided)
                      Text(
                        l10n.recordsVoided,
                        style: const TextStyle(
                          color: Color(0xffa63f39),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    Icon(
                      _open
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      color: muted,
                      size: 20,
                    ),
                  ],
                ),
              ],
            ),
            if (_open) ...[
              const SizedBox(height: 10),
              const Divider(height: 1, color: line),
              const SizedBox(height: 8),
              for (final item in items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${item['quantity']} × ${(item['product'] as Map?)?['name'] ?? ''}',
                          style: const TextStyle(color: ink, fontSize: 13),
                        ),
                      ),
                      Text(
                        '${money(item['unitCost'])}  ·  ${money(item['lineTotal'])}',
                        style: const TextStyle(color: muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              if (notes.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    notes,
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExpensesSummary extends StatelessWidget {
  const _ExpensesSummary({required this.rows});
  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final byCategory = <String, double>{};
    var total = 0.0;
    for (final row in rows) {
      final amount = asDouble(row['amount']);
      total += amount;
      final category = '${row['category'] ?? ''}'.trim();
      final name = category.isEmpty ? l10n.moreExpenseGeneral : category;
      byCategory[name] = (byCategory[name] ?? 0) + amount;
    }
    final categories = byCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return _TotalCard(
      label: l10n.expensesTotal,
      amount: total,
      count: l10n.expensesCount(rows.length),
      children: [
        if (categories.length > 1) ...[
          const SizedBox(height: 12),
          const Divider(height: 1, color: line),
          const SizedBox(height: 10),
          Text(
            l10n.expensesByCategory,
            style: const TextStyle(
              color: muted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          for (final entry in categories)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      entry.key,
                      style: const TextStyle(color: ink, fontSize: 13),
                    ),
                  ),
                  Text(
                    money(entry.value),
                    style: const TextStyle(
                      color: ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.expense});
  final Map<String, dynamic> expense;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final category = '${expense['category'] ?? ''}'.trim();
    final by = '${expense['recordedBy'] ?? ''}'.trim();
    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xfff2eafa),
            child: Icon(
              Icons.receipt_outlined,
              color: Color(0xff7655a3),
              size: 19,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${expense['description']}',
                  style: const TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${category.isEmpty ? l10n.moreExpenseGeneral : category} · ${dateLabel(expense['createdAt'])}',
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
                if (by.isNotEmpty)
                  Text(
                    l10n.recordsBy(by),
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '− ${money(expense['amount'])}',
            style: const TextStyle(
              color: Color(0xffad574c),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
