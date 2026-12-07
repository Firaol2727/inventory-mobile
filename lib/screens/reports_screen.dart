import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/app_state.dart';
import '../l10n/l10n.dart';
import '../widgets/common.dart';
import 'staff_performance_screen.dart';

enum _ReportPeriod { weekly, monthly, yearly }

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key, required this.state});
  final AppState state;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  _ReportPeriod _period = _ReportPeriod.monthly;
  String _groupBy = 'total';
  int _year = DateTime.now().year;
  int _month = DateTime.now().month;
  String _categoryId = '';
  String _productId = '';
  bool _loading = false;
  String? _error;
  Map<String, dynamic>? _report;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  DateTime get _start {
    switch (_period) {
      case _ReportPeriod.weekly:
        final today = DateTime.now();
        final date = DateTime(today.year, today.month, today.day);
        return date.subtract(Duration(days: date.weekday - 1));
      case _ReportPeriod.monthly:
        return DateTime(_year, _month);
      case _ReportPeriod.yearly:
        return DateTime(_year);
    }
  }

  DateTime get _endExclusive {
    switch (_period) {
      case _ReportPeriod.weekly:
        return _start.add(const Duration(days: 7));
      case _ReportPeriod.monthly:
        return DateTime(_year, _month + 1);
      case _ReportPeriod.yearly:
        return DateTime(_year + 1);
    }
  }

  String _iso(DateTime value) => value.toUtc().toIso8601String();

  String get _rangeLabel => switch (_period) {
    _ReportPeriod.weekly =>
      '${_dateLabel(_start)} – ${_dateLabel(_endExclusive.subtract(const Duration(days: 1)))}',
    _ReportPeriod.monthly => '${_monthName(_month)} $_year',
    _ReportPeriod.yearly => '$_year',
  };

  List<String> get _months => context.l10n.monthsShort.split(' ');
  String _monthName(int month) => _months[month - 1];
  String _dateLabel(DateTime date) =>
      '${date.day} ${_monthName(date.month)} ${date.year}';

  Future<void> _load() async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.state.api.get(
        '/reports/sales',
        query: {
          'from': _iso(_start),
          'to': _iso(_endExclusive),
          'groupBy': _groupBy,
          'bucket': _period == _ReportPeriod.yearly ? 'month' : 'day',
          'offsetMinutes': '${DateTime.now().timeZoneOffset.inMinutes}',
          if (_categoryId.isNotEmpty) 'categoryId': _categoryId,
          if (_productId.isNotEmpty) 'productId': _productId,
        },
      );
      if (!mounted || requestId != _requestId) return;
      setState(() => _report = Map<String, dynamic>.from(result as Map));
    } on ApiException catch (error) {
      if (mounted && requestId == _requestId)
        setState(() => _error = error.message);
    } catch (error) {
      if (mounted && requestId == _requestId)
        setState(() => _error = error.toString());
    } finally {
      if (mounted && requestId == _requestId) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summary = _report?['summary'] as Map? ?? const {};
    final rows = _report?['rows'] as List? ?? const [];
    final products = widget.state.products.where((raw) {
      final product = raw as Map;
      return _categoryId.isEmpty ||
          '${product['categoryId'] ?? (product['category'] as Map?)?['id'] ?? ''}' ==
              _categoryId;
    }).toList();
    return Column(
      children: [
        PageHeader(
          title: widget.state.isOwner ? l10n.tabReports : l10n.tabMySales,
          subtitle: widget.state.isOwner
              ? _rangeLabel
              : l10n.reportsOnlyYourSales(_rangeLabel),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: SegmentedButton<_ReportPeriod>(
            segments: [
              ButtonSegment(
                value: _ReportPeriod.weekly,
                label: Text(l10n.reportsWeek),
              ),
              ButtonSegment(
                value: _ReportPeriod.monthly,
                label: Text(l10n.reportsMonth),
              ),
              ButtonSegment(
                value: _ReportPeriod.yearly,
                label: Text(l10n.reportsYear),
              ),
            ],
            selected: {_period},
            onSelectionChanged: (selection) {
              setState(() {
                _period = selection.first;
                if (_period == _ReportPeriod.yearly) _month = 1;
              });
              _load();
            },
          ),
        ),
        if (_period != _ReportPeriod.weekly)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Row(
              children: [
                if (_period == _ReportPeriod.monthly) ...[
                  Expanded(
                    flex: 2,
                    child: DropdownButtonFormField<int>(
                      initialValue: _month,
                      decoration: InputDecoration(labelText: l10n.reportsMonth),
                      items: List.generate(
                        12,
                        (i) => DropdownMenuItem(
                          value: i + 1,
                          child: Text(_months[i]),
                        ),
                      ),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _month = value);
                          _load();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _year,
                    decoration: InputDecoration(labelText: l10n.reportsYear),
                    items: List.generate(7, (i) {
                      final year = DateTime.now().year - i;
                      return DropdownMenuItem(
                        value: year,
                        child: Text('$year'),
                      );
                    }),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _year = value);
                        _load();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _categoryId,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.reportsCategory),
                  items: [
                    DropdownMenuItem(
                      value: '',
                      child: Text(l10n.reportsAllCategories),
                    ),
                    ...widget.state.categories.map((raw) {
                      final category = raw as Map;
                      return DropdownMenuItem(
                        value: '${category['id']}',
                        child: Text(
                          '${category['name']}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _categoryId = value ?? '';
                      _productId = '';
                    });
                    _load();
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _productId,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.reportsProduct),
                  items: [
                    DropdownMenuItem(
                      value: '',
                      child: Text(l10n.reportsAllProducts),
                    ),
                    ...products.map((raw) {
                      final product = raw as Map;
                      return DropdownMenuItem(
                        value: '${product['id']}',
                        child: Text(
                          '${product['name']}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }),
                  ],
                  onChanged: (value) {
                    setState(() => _productId = value ?? '');
                    _load();
                  },
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Wrap(
            spacing: 8,
            children: [
              _groupChip('total', l10n.reportsTotals),
              _groupChip('product', l10n.reportsByProduct),
              _groupChip('category', l10n.reportsByCategory),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              children: [
                if (_loading && _report == null)
                  const Padding(
                    padding: EdgeInsets.only(top: 60),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_error != null)
                  SurfaceCard(
                    child: EmptyState(
                      title: l10n.reportsLoadError,
                      message: _error!,
                      icon: Icons.cloud_off_outlined,
                    ),
                  )
                else ...[
                  if (_loading) const LinearProgressIndicator(minHeight: 2),
                  // Show summary and chart only on "Totals" tab
                  if (_groupBy == 'total') ...[
                    _summaryGrid(summary),
                    const SizedBox(height: 18),
                    _chartCard(_report?['series'] as List? ?? const []),
                    if (widget.state.isOwner) ...[
                      const SizedBox(height: 12),
                      _staffShortcut(),
                    ],
                  ],
                  // Show only breakdown list on "By product" and "By category" tabs
                  if (_groupBy == 'product') ...[
                    const SizedBox(height: 10),
                    SectionTitle(
                      l10n.reportsProductBreakdown,
                      trailing: Text(
                        l10n.reportsItemCount(rows.length),
                        style: const TextStyle(color: muted, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (rows.isEmpty)
                      SurfaceCard(
                        child: EmptyState(
                          title: l10n.reportsNoSalesInPeriod,
                          message: l10n.reportsProductsEmpty,
                          icon: Icons.bar_chart_rounded,
                        ),
                      )
                    else
                      ...rows.map((raw) => _breakdownRow(raw as Map)),
                  ] else if (_groupBy == 'category') ...[
                    const SizedBox(height: 10),
                    SectionTitle(
                      l10n.reportsCategoryBreakdown,
                      trailing: Text(
                        l10n.reportsCategoryCount(rows.length),
                        style: const TextStyle(color: muted, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (rows.isEmpty)
                      SurfaceCard(
                        child: EmptyState(
                          title: l10n.reportsNoSalesInPeriod,
                          message: l10n.reportsCategoriesEmpty,
                          icon: Icons.bar_chart_rounded,
                        ),
                      )
                    else
                      ...rows.map((raw) => _breakdownRow(raw as Map)),
                  ],
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _groupChip(String value, String label) => ChoiceChip(
    label: Text(label),
    selected: _groupBy == value,
    selectedColor: const Color(0xffdcefeb),
    onSelected: (_) {
      setState(() => _groupBy = value);
      _load();
    },
  );

  List<_ChartPoint> _chartPoints(List rawSeries) {
    final series = <String, Map>{};
    for (final raw in rawSeries) {
      final row = raw as Map;
      final date = DateTime.tryParse('${row['date']}')?.toUtc();
      if (date == null) continue;
      series['${date.year}-${date.month}-${date.day}'] = row;
    }
    final count = switch (_period) {
      _ReportPeriod.weekly => 7,
      _ReportPeriod.monthly => DateTime(_year, _month + 1, 0).day,
      _ReportPeriod.yearly => 12,
    };
    return List.generate(count, (index) {
      final date = switch (_period) {
        _ReportPeriod.weekly => _start.add(Duration(days: index)),
        _ReportPeriod.monthly => DateTime(_year, _month, index + 1),
        _ReportPeriod.yearly => DateTime(_year, index + 1),
      };
      final row = series['${date.year}-${date.month}-${date.day}'];
      final label = switch (_period) {
        _ReportPeriod.weekly => context.l10n.reportsWeekdaysShort.split(
          ' ',
        )[index],
        _ReportPeriod.monthly => '${index + 1}',
        _ReportPeriod.yearly => _months[index],
      };
      return _ChartPoint(
        label,
        asDouble(row?['revenue']),
        asDouble(row?['netProfit']),
      );
    });
  }

  /// Owner shortcut to sales and profit per person.
  Widget _staffShortcut() => Card(
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      contentPadding: const EdgeInsets.fromLTRB(16, 4, 10, 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: const Color(0xffe5f2ef),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.leaderboard_outlined, color: green),
      ),
      title: Text(
        context.l10n.reportsSalesByStaff,
        style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(context.l10n.reportsSalesByStaffSubtitle),
      trailing: const Icon(Icons.chevron_right_rounded, color: muted),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => StaffPerformanceScreen(state: widget.state),
        ),
      ),
    ),
  );

  Widget _chartCard(List rawSeries) {
    final points = _chartPoints(rawSeries);
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.state.isOwner
                ? context.l10n.reportsChartTitleOwner
                : context.l10n.reportsChartTitle,
            style: const TextStyle(
              color: ink,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 3),
          Text(_rangeLabel, style: const TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 8),
          SizedBox(
            height: 214,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final plotWidth = math
                    .max(constraints.maxWidth, points.length * 48.0)
                    .toDouble();
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: plotWidth,
                    child: CustomPaint(
                      painter: _BarsPainter(
                        points,
                        showProfit: widget.state.isOwner,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 18,
            children: [
              _legend(const Color(0xff177e73), context.l10n.reportsTotalSales),
              if (widget.state.isOwner)
                _legend(const Color(0xfff2a65a), context.l10n.reportsNetProfit),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legend(Color color, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(color: muted, fontSize: 11)),
    ],
  );

  Widget _summaryGrid(Map summary) => LayoutBuilder(
    builder: (context, constraints) {
      final width = (constraints.maxWidth - 10) / 2;
      final l10n = context.l10n;
      final metrics = [
        (
          l10n.reportsSalesRevenue,
          money(summary['revenue']),
          Icons.trending_up_rounded,
        ),
        (
          l10n.reportsUnitsSold,
          '${asNum(summary['units'])}',
          Icons.inventory_2_outlined,
        ),
        (
          l10n.reportsTransactions,
          '${asNum(summary['transactions'])}',
          Icons.receipt_long_outlined,
        ),
        (
          l10n.reportsDiscounts,
          money(summary['discounts']),
          Icons.local_offer_outlined,
        ),
        if (widget.state.isOwner) ...[
          (
            l10n.reportsCostOfGoods,
            money(summary['cost']),
            Icons.payments_outlined,
          ),
          (
            l10n.reportsGrossProfit,
            money(summary['grossProfit']),
            Icons.show_chart_rounded,
          ),
          (
            l10n.reportsExpenses,
            money(summary['expenses']),
            Icons.money_off_csred_outlined,
          ),
          (
            l10n.reportsNetProfit,
            money(summary['netProfit']),
            Icons.account_balance_wallet_outlined,
          ),
        ],
      ];
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: metrics
            .map(
              (metric) => SizedBox(
                width: width,
                child: SurfaceCard(
                  padding: const EdgeInsets.all(13),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(metric.$3, color: green, size: 19),
                      const SizedBox(height: 9),
                      Text(
                        metric.$2,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        metric.$1,
                        style: const TextStyle(color: muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      );
    },
  );

  Widget _breakdownRow(Map row) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${row['name'] ?? context.l10n.reportsUncategorised}',
            style: const TextStyle(color: ink, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _rowMetric(context.l10n.reportsUnits, '${asNum(row['units'])}'),
              _rowMetric(context.l10n.reportsRevenue, money(row['revenue'])),
              if (widget.state.isOwner)
                _rowMetric(context.l10n.reportsCost, money(row['cost'])),
              if (widget.state.isOwner)
                _rowMetric(
                  context.l10n.reportsGrossProfit,
                  money(row['grossProfit']),
                ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _rowMetric(String label, String value) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: '$label ',
          style: const TextStyle(color: muted, fontSize: 11),
        ),
        TextSpan(
          text: value,
          style: const TextStyle(
            color: ink,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _ChartPoint {
  const _ChartPoint(this.label, this.sales, this.profit);
  final String label;
  final double sales;
  final double profit;
}

class _BarsPainter extends CustomPainter {
  _BarsPainter(this.points, {required this.showProfit});
  final List<_ChartPoint> points;
  final bool showProfit;

  @override
  void paint(Canvas canvas, Size size) {
    const top = 8.0, bottom = 28.0, left = 2.0, right = 2.0;
    final chartHeight = size.height - top - bottom;
    final minValue = showProfit
        ? math.min(0.0, points.fold<double>(0, (v, p) => math.min(v, p.profit)))
        : 0.0;
    final maxValue = points.fold<double>(
      0,
      (v, p) =>
          math.max(v, math.max(p.sales, showProfit ? p.profit : 0)).toDouble(),
    );
    final range = math.max(1.0, maxValue - minValue).toDouble();
    final zeroY = top + maxValue / range * chartHeight;
    final grid = Paint()
      ..color = const Color(0xffe8ecea)
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final y = top + chartHeight * i / 3;
      canvas.drawLine(Offset(left, y), Offset(size.width - right, y), grid);
    }
    final salesPaint = Paint()..color = const Color(0xff177e73);
    final profitPaint = Paint()..color = const Color(0xfff2a65a);
    final labelStyle = const TextStyle(color: muted, fontSize: 10);
    final step = (size.width - left - right) / points.length;
    final barWidth = math.min(15.0, step * (showProfit ? .31 : .48)).toDouble();
    for (var i = 0; i < points.length; i++) {
      final point = points[i];
      final center = left + step * (i + .5);
      final values = showProfit ? [point.sales, point.profit] : [point.sales];
      for (var j = 0; j < values.length; j++) {
        final value = values[j];
        final y = top + (maxValue - value) / range * chartHeight;
        final rect = Rect.fromLTRB(
          center +
              (j - (values.length - 1) / 2) * (barWidth + 3) -
              barWidth / 2,
          math.min(y, zeroY),
          center +
              (j - (values.length - 1) / 2) * (barWidth + 3) +
              barWidth / 2,
          math.max(y, zeroY),
        );
        if (rect.height > .5)
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(3)),
            j == 0 ? salesPaint : profitPaint,
          );
      }
      final tp = TextPainter(
        text: TextSpan(text: point.label, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(center - tp.width / 2, size.height - 19));
    }
  }

  @override
  bool shouldRepaint(covariant _BarsPainter oldDelegate) =>
      oldDelegate.points != points || oldDelegate.showProfit != showProfit;
}
