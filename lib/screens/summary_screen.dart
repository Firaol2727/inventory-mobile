import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../core/api_client.dart';
import '../core/app_state.dart';
import '../core/tax_settings.dart';
import '../l10n/l10n.dart';
import '../widgets/common.dart';

/// Whether the summary covers a month or a whole year.
enum SummaryPeriod { month, year }

/// The figures on the business summary for one period.
class BusinessSummary {
  const BusinessSummary({
    required this.sales,
    required this.salesCount,
    required this.costOfGoods,
    required this.expenses,
    required this.profit,
    required this.stockBought,
  });

  final double sales;
  final int salesCount;
  final double costOfGoods;
  final double expenses;
  final double profit;

  /// Total of the purchases in the period, or null when there are too many to
  /// add up here and the total would be too low.
  final double? stockBought;
}

/// Sales, costs and profit for a month or a year, from data Koo already keeps.
/// Needs no setup. Months and years follow the calendar on screen: Ethiopian
/// in Amharic and Afaan Oromo, Gregorian in English.
class SummaryScreen extends StatefulWidget {
  const SummaryScreen({
    super.key,
    required this.state,
    this.today,
    this.onShare,
  });
  final AppState state;

  /// For tests; defaults to now.
  final DateTime? today;

  /// For tests; defaults to the phone's share sheet.
  final Future<void> Function(String text, String title)? onShare;

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  late final DateTime _today;
  late DateTime _anchor;
  SummaryPeriod _period = SummaryPeriod.month;
  BusinessSummary? _summary;
  TaxSettings _tax = TaxSettings.none;
  bool _loading = true;
  String? _error;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _today = DateUtils.dateOnly(widget.today ?? DateTime.now());
    _anchor = _today;
    _load();
    widget.state.loadTaxSettings().then((tax) {
      if (mounted) setState(() => _tax = tax);
    });
  }

  DateTime get _start => _period == SummaryPeriod.month
      ? monthStartOf(_anchor)
      : yearStartOf(_anchor);

  DateTime get _endExclusive => _period == SummaryPeriod.month
      ? nextMonthStartOf(_anchor)
      : nextYearStartOf(_anchor);

  /// There is nothing to show for a period that has not started.
  bool get _canGoNext => !_endExclusive.isAfter(_today);

  String get _periodLabel {
    final p = calendarParts(_start);
    return _period == SummaryPeriod.month
        ? '${monthName(p.month)} ${p.year}'
        : '${p.year}';
  }

  /// The tax line's label: "Tax on sales (2%)" or "Tax on profit (30%)".
  String _taxLabel() {
    final l10n = context.l10n;
    final rate = formatRate(_tax.rate);
    return _tax.base == TaxBase.profit
        ? l10n.summaryTaxLineProfit(rate)
        : l10n.summaryTaxLine(rate);
  }

  double _taxAmount(BusinessSummary s) =>
      _tax.on(sales: s.sales, profit: s.profit);

  Future<void> _load() async {
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final start = _start;
      final end = _endExclusive;
      final api = widget.state.api;
      final results = await Future.wait<dynamic>([
        api.get(
          '/reports/sales',
          query: {
            // Always Gregorian instants, whatever calendar is on screen.
            'from': start.toUtc().toIso8601String(),
            'to': end.toUtc().toIso8601String(),
            'groupBy': 'total',
            'bucket': 'month',
            'offsetMinutes': '${DateTime.now().timeZoneOffset.inMinutes}',
          },
        ),
        widget.state.loadPurchases(start, DateUtils.addDaysToDate(end, -1)),
      ]);
      if (!mounted || request != _request) return;
      final summary =
          (results[0] as Map)['summary'] as Map? ?? const <String, dynamic>{};
      final purchases = results[1] as List<Map<String, dynamic>>;
      setState(() {
        _summary = BusinessSummary(
          sales: asDouble(summary['revenue']),
          salesCount: asNum(summary['transactions']).toInt(),
          costOfGoods: asDouble(summary['cost']),
          expenses: asDouble(summary['expenses']),
          profit: asDouble(summary['netProfit']),
          // The list stops at a fixed size; a total built from a cut-off list
          // would be too low, so say so instead of showing it.
          stockBought: purchases.length >= AppState.recordListLimit
              ? null
              : purchases
                    .where((row) => '${row['status']}' != 'VOIDED')
                    .fold<double>(
                      0,
                      (sum, row) => sum + asDouble(row['totalAmount']),
                    ),
        );
      });
    } on ApiException catch (e) {
      if (mounted && request == _request) setState(() => _error = e.message);
    } catch (e) {
      if (mounted && request == _request) setState(() => _error = '$e');
    } finally {
      if (mounted && request == _request) setState(() => _loading = false);
    }
  }

  void _move(DateTime anchor) {
    setState(() => _anchor = anchor);
    _load();
  }

  String _shareText(BusinessSummary s) {
    final l10n = context.l10n;
    final lines = [
      l10n.summaryShareTitle(_periodLabel),
      '${l10n.summarySales}: ${money(s.sales)} (${l10n.summarySalesCount(s.salesCount)})',
      '${l10n.summaryCostOfGoods}: − ${money(s.costOfGoods)}',
      '${l10n.reportsExpenses}: − ${money(s.expenses)}',
      '${l10n.summaryProfit}: ${money(s.profit)}',
      if (_tax.enabled) '${_taxLabel()}: ${money(_taxAmount(s))}',
      if (s.stockBought != null)
        '${l10n.summaryStockBought}: ${money(s.stockBought)}',
    ];
    return lines.join('\n');
  }

  Future<void> _editTax() async {
    final result = await showModalBottomSheet<TaxSettings>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TaxSheet(initial: _tax),
    );
    if (result == null || !mounted) return;
    await widget.state.saveTaxSettings(result);
    if (mounted) setState(() => _tax = result);
  }

  Future<void> _share(BusinessSummary s) async {
    final text = _shareText(s);
    final title = context.l10n.summaryShareTitle(_periodLabel);
    final share = widget.onShare;
    if (share != null) return share(text, title);
    await SharePlus.instance.share(ShareParams(text: text, subject: title));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final material = MaterialLocalizations.of(context);
    final summary = _summary;
    final isMonth = _period == SummaryPeriod.month;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.summaryTile)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _load,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              SegmentedButton<SummaryPeriod>(
                key: const ValueKey('summary-period'),
                showSelectedIcon: false,
                expandedInsets: EdgeInsets.zero,
                segments: [
                  ButtonSegment(
                    value: SummaryPeriod.month,
                    label: Text(l10n.reportsMonth),
                  ),
                  ButtonSegment(
                    value: SummaryPeriod.year,
                    label: Text(l10n.reportsYear),
                  ),
                ],
                selected: {_period},
                onSelectionChanged: (selection) {
                  setState(() => _period = selection.first);
                  _load();
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  IconButton(
                    key: const ValueKey('summary-previous'),
                    tooltip: isMonth
                        ? material.previousMonthTooltip
                        : material.previousPageTooltip,
                    onPressed: () =>
                        _move(DateUtils.addDaysToDate(_start, -1)),
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: Text(
                      _periodLabel,
                      key: const ValueKey('summary-period-label'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('summary-next'),
                    tooltip: isMonth
                        ? material.nextMonthTooltip
                        : material.nextPageTooltip,
                    onPressed: _canGoNext ? () => _move(_endExclusive) : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (_loading) const LinearProgressIndicator(minHeight: 2),
              if (_error != null)
                SurfaceCard(
                  child: Column(
                    children: [
                      EmptyState(
                        title: l10n.reportsLoadError,
                        message: _error!,
                        icon: Icons.cloud_off_outlined,
                      ),
                      TextButton(onPressed: _load, child: Text(l10n.retry)),
                    ],
                  ),
                )
              else if (summary != null) ...[
                const SizedBox(height: 8),
                _figures(summary),
                if (_tax.enabled) ...[
                  const SizedBox(height: 12),
                  SurfaceCard(
                    child: _line(
                      key: 'tax',
                      label: _taxLabel(),
                      value: money(_taxAmount(summary)),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                _stockBought(summary),
                const SizedBox(height: 14),
                Text(
                  l10n.summaryEstimateNote,
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    key: const ValueKey('summary-tax-setup'),
                    onPressed: _editTax,
                    icon: const Icon(Icons.percent_rounded, size: 18),
                    label: Text(
                      _tax.enabled
                          ? l10n.summaryTaxChange
                          : l10n.summaryTaxSetup,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                PrimaryButton(
                  key: const ValueKey('summary-share'),
                  label: l10n.summaryShare,
                  icon: Icons.ios_share_rounded,
                  onPressed: () => _share(summary),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _figures(BusinessSummary s) {
    final l10n = context.l10n;
    final loss = s.profit < 0;
    return SurfaceCard(
      child: Column(
        children: [
          _line(
            key: 'sales',
            label: l10n.summarySales,
            detail: l10n.summarySalesCount(s.salesCount),
            value: money(s.sales),
          ),
          const Divider(height: 24, color: line),
          _line(
            key: 'cost',
            label: l10n.summaryCostOfGoods,
            value: '− ${money(s.costOfGoods)}',
          ),
          const SizedBox(height: 14),
          _line(
            key: 'expenses',
            label: l10n.reportsExpenses,
            value: '− ${money(s.expenses)}',
          ),
          const Divider(height: 24, color: line),
          _line(
            key: 'profit',
            label: l10n.summaryProfit,
            value: money(s.profit),
            strong: true,
            color: loss ? const Color(0xffa63f39) : green,
          ),
        ],
      ),
    );
  }

  Widget _stockBought(BusinessSummary s) {
    final l10n = context.l10n;
    final amount = s.stockBought;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (amount != null)
            _line(
              key: 'stock',
              label: l10n.summaryStockBought,
              value: money(amount),
            )
          else
            Text(
              l10n.summaryStockBoughtTooMany,
              key: const ValueKey('summary-stock-too-many'),
              style: const TextStyle(color: muted),
            ),
          const SizedBox(height: 8),
          Text(
            l10n.summaryStockBoughtNote,
            style: const TextStyle(color: muted, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _line({
    required String key,
    required String label,
    required String value,
    String? detail,
    bool strong = false,
    Color color = ink,
  }) => LayoutBuilder(
    // The label takes the room the amount leaves, and the amount is flush to
    // the end so the figures line up in a column. A long amount shrinks to
    // fit (at most 60% of the row) instead of overflowing.
    builder: (context, box) => Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: ink,
                  fontSize: strong ? 17 : 14,
                  fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
              if (detail != null)
                Text(
                  detail,
                  style: const TextStyle(color: muted, fontSize: 12),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: box.maxWidth * 0.6),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              value,
              key: ValueKey('summary-$key'),
              maxLines: 1,
              style: TextStyle(
                color: color,
                fontSize: strong ? 22 : 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Asks whether the owner pays a tax that is a share of sales, and the rate.
class _TaxSheet extends StatefulWidget {
  const _TaxSheet({required this.initial});
  final TaxSettings initial;

  @override
  State<_TaxSheet> createState() => _TaxSheetState();
}

class _TaxSheetState extends State<_TaxSheet> {
  late bool _enabled = widget.initial.enabled;
  late TaxBase _base = widget.initial.base;
  late final TextEditingController _rate = TextEditingController(
    text: widget.initial.rate > 0 ? formatRate(widget.initial.rate) : '',
  );
  String? _error;

  @override
  void dispose() {
    _rate.dispose();
    super.dispose();
  }

  void _save() {
    final parsed = TaxSettings.parseRate(_rate.text);
    if (_enabled && parsed == null) {
      setState(() => _error = context.l10n.summaryTaxInvalid);
      return;
    }
    // Switching it off keeps the last rate, so turning it on again remembers it.
    Navigator.pop(
      context,
      TaxSettings(
        enabled: _enabled,
        rate: parsed ?? widget.initial.rate,
        base: _base,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .9,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xfff7f8f7),
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              21,
              15,
              21,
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
                  l10n.summaryTaxTitle,
                  style: const TextStyle(
                    fontSize: 22,
                    color: ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                // Its own Material layer: the sheet's coloured box would hide
                // the row's tap ripple otherwise.
                Material(
                  color: Colors.transparent,
                  child: SwitchListTile(
                    key: const ValueKey('tax-enabled'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.summaryTaxSwitch,
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    value: _enabled,
                    onChanged: (value) => setState(() {
                      _enabled = value;
                      _error = null;
                    }),
                  ),
                ),
                if (_enabled) ...[
                  const SizedBox(height: 6),
                  Text(
                    l10n.summaryTaxBaseQuestion,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<TaxBase>(
                    key: const ValueKey('tax-base'),
                    showSelectedIcon: false,
                    expandedInsets: EdgeInsets.zero,
                    segments: [
                      ButtonSegment(
                        value: TaxBase.sales,
                        label: Text(l10n.summarySales),
                      ),
                      ButtonSegment(
                        value: TaxBase.profit,
                        label: Text(l10n.summaryProfit),
                      ),
                    ],
                    selected: {_base},
                    onSelectionChanged: (selection) =>
                        setState(() => _base = selection.first),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    key: const ValueKey('tax-rate'),
                    controller: _rate,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.summaryTaxRate,
                      suffixText: '%',
                      errorText: _error,
                    ),
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                    onSubmitted: (_) => _save(),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _base == TaxBase.profit
                        ? l10n.summaryTaxHelpProfit
                        : l10n.summaryTaxHelp,
                    style: const TextStyle(
                      color: muted,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                PrimaryButton(
                  key: const ValueKey('tax-save'),
                  label: l10n.save,
                  icon: Icons.check_rounded,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
