import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/app_state.dart';
import '../widgets/common.dart';

enum StaffPeriod { today, week, month }

/// Owner-only: how much each person sold and the profit it made, for today,
/// this week or this month. One choice, two totals, one list.
class StaffPerformanceScreen extends StatefulWidget {
  const StaffPerformanceScreen({super.key, required this.state, this.now});
  final AppState state;

  /// Fixed "now" for tests.
  final DateTime Function()? now;

  @override
  State<StaffPerformanceScreen> createState() => _StaffPerformanceScreenState();
}

class _StaffPerformanceScreenState extends State<StaffPerformanceScreen> {
  StaffPeriod _period = StaffPeriod.today;
  Map<String, dynamic>? _report;
  String? _error;
  bool _loading = true;
  int _requestId = 0;

  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  DateTime get _now => (widget.now ?? DateTime.now)();

  DateTime get _start {
    final now = _now;
    final today = DateTime(now.year, now.month, now.day);
    return switch (_period) {
      StaffPeriod.today => today,
      StaffPeriod.week => today.subtract(Duration(days: today.weekday - 1)),
      StaffPeriod.month => DateTime(now.year, now.month),
    };
  }

  DateTime get _end {
    final start = _start;
    return switch (_period) {
      StaffPeriod.today => DateTime(start.year, start.month, start.day + 1),
      StaffPeriod.week => DateTime(start.year, start.month, start.day + 7),
      StaffPeriod.month => DateTime(start.year, start.month + 1),
    };
  }

  String _short(DateTime d) =>
      '${d.day} ${_months[d.month - 1].substring(0, 3)}';

  String get _rangeLabel {
    final start = _start;
    return switch (_period) {
      StaffPeriod.today => 'Today, ${_short(start)}',
      StaffPeriod.week =>
        '${_short(start)} – ${_short(_end.subtract(const Duration(days: 1)))}',
      StaffPeriod.month => '${_months[start.month - 1]} ${start.year}',
    };
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final requestId = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.state.api.get(
        '/reports/staff',
        query: {
          'from': _start.toUtc().toIso8601String(),
          'to': _end.toUtc().toIso8601String(),
        },
      );
      if (!mounted || requestId != _requestId) return;
      setState(() => _report = Map<String, dynamic>.from(result as Map));
    } on ApiException catch (e) {
      if (mounted && requestId == _requestId) {
        setState(() => _error = e.message);
      }
    } catch (e) {
      if (mounted && requestId == _requestId) {
        setState(() => _error = e.toString());
      }
    } finally {
      if (mounted && requestId == _requestId) setState(() => _loading = false);
    }
  }

  void _setPeriod(StaffPeriod period) {
    if (period == _period) return;
    setState(() => _period = period);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final totals = _report?['totals'] as Map? ?? const {};
    final people = (_report?['people'] as List? ?? const [])
        .map((raw) => Map<String, dynamic>.from(raw as Map))
        .toList();
    final totalRevenue = asDouble(totals['revenue']);

    return Scaffold(
      appBar: AppBar(title: const Text('Staff performance')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            SegmentedButton<StaffPeriod>(
              segments: const [
                ButtonSegment(value: StaffPeriod.today, label: Text('Today')),
                ButtonSegment(
                  value: StaffPeriod.week,
                  label: Text('This week'),
                ),
                ButtonSegment(
                  value: StaffPeriod.month,
                  label: Text('This month'),
                ),
              ],
              selected: {_period},
              showSelectedIcon: false,
              onSelectionChanged: (value) => _setPeriod(value.first),
            ),
            const SizedBox(height: 10),
            Text(
              _rangeLabel,
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted, fontSize: 13),
            ),
            const SizedBox(height: 16),
            if (_error != null)
              EmptyState(
                title: 'Could not load',
                message: '$_error\nPull down to try again.',
                icon: Icons.cloud_off_rounded,
              )
            else if (_report == null)
              const Padding(
                padding: EdgeInsets.only(top: 60),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              AnimatedOpacity(
                opacity: _loading ? 0.5 : 1,
                duration: const Duration(milliseconds: 150),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _TotalCard(
                            label: 'Sales',
                            value: money(totals['revenue']),
                            note:
                                '${totals['transactions'] ?? 0} ${_plural(totals['transactions'], 'sale')}',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _TotalCard(
                            label: 'Profit',
                            value: money(totals['profit']),
                            note: 'After item costs',
                            valueColor: _profitColor(totals['profit']),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    const SectionTitle('By person'),
                    const SizedBox(height: 10),
                    if (totalRevenue == 0)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(switch (_period) {
                          StaffPeriod.today => 'No sales yet today.',
                          StaffPeriod.week => 'No sales yet this week.',
                          StaffPeriod.month => 'No sales yet this month.',
                        }, style: const TextStyle(color: muted)),
                      ),
                    for (final person in people) ...[
                      _PersonCard(person: person, totalRevenue: totalRevenue),
                      const SizedBox(height: 9),
                    ],
                    if (people.length <= 1)
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Text(
                          'Add sales staff in More → Sales staff access to compare them here.',
                          style: TextStyle(color: muted, fontSize: 13),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _plural(dynamic count, String word) =>
    asNum(count) == 1 ? word : '${word}s';

Color _profitColor(dynamic profit) =>
    asDouble(profit) < 0 ? const Color(0xffac5149) : green;

class _TotalCard extends StatelessWidget {
  const _TotalCard({
    required this.label,
    required this.value,
    required this.note,
    this.valueColor = ink,
  });
  final String label;
  final String value;
  final String note;
  final Color valueColor;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.all(15),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: muted, fontSize: 13)),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 3),
        Text(note, style: const TextStyle(color: muted, fontSize: 12)),
      ],
    ),
  );
}

class _PersonCard extends StatelessWidget {
  const _PersonCard({required this.person, required this.totalRevenue});
  final Map<String, dynamic> person;
  final double totalRevenue;

  @override
  Widget build(BuildContext context) {
    final name =
        '${person['name'] ?? person['email'] ?? person['phone'] ?? 'Unknown'}';
    final revenue = asDouble(person['revenue']);
    final share = totalRevenue > 0 ? revenue / totalRevenue : 0.0;
    final isYou = person['isYou'] == true;
    final former = person['former'] == true;
    final tag = isYou
        ? 'You'
        : former
        ? 'Left shop'
        : person['role'] == 'OWNER'
        ? 'Owner'
        : null;

    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor: const Color(0xffe5f2ef),
                child: Text(
                  name.isEmpty ? '?' : name[0].toUpperCase(),
                  style: const TextStyle(
                    color: green,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: ink,
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        if (tag != null) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xffeef2f1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              tag,
                              style: const TextStyle(
                                color: muted,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${person['transactions'] ?? 0} ${_plural(person['transactions'], 'sale')}',
                      style: const TextStyle(color: muted, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    money(revenue),
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Profit ${money(person['profit'])}',
                    style: TextStyle(
                      color: _profitColor(person['profit']),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (totalRevenue > 0) ...[
            const SizedBox(height: 11),
            Semantics(
              label: '${(share * 100).round()} percent of all sales',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: share,
                  minHeight: 5,
                  backgroundColor: const Color(0xffeef2f1),
                  color: green,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
