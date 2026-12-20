import 'package:flutter/material.dart';
import '../core/ethiopian_calendar.dart';
import '../l10n/l10n.dart';
import 'common.dart';

/// Picks one day. In English this is Flutter's own date picker. In Amharic and
/// Afaan Oromo it is an Ethiopian-calendar picker. Either way the result is an
/// ordinary Gregorian [DateTime], which is what the rest of the app and the
/// API use.
Future<DateTime?> pickDate(
  BuildContext context, {
  required DateTime initial,
  required DateTime first,
  required DateTime last,
}) async {
  if (!showsEthiopianDates) {
    return showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
  }
  final picked = await showDialog<DateTimeRange>(
    context: context,
    builder: (_) => EthiopianDatePickerDialog(
      first: first,
      last: last,
      initialStart: initial,
      initialEnd: initial,
      range: false,
    ),
  );
  return picked?.start;
}

/// Picks a first and last day, like [pickDate].
Future<DateTimeRange?> pickDateRange(
  BuildContext context, {
  required DateTimeRange initial,
  required DateTime first,
  required DateTime last,
}) {
  if (!showsEthiopianDates) {
    return showDateRangePicker(
      context: context,
      initialDateRange: initial,
      firstDate: first,
      lastDate: last,
    );
  }
  return showDialog<DateTimeRange>(
    context: context,
    builder: (_) => EthiopianDatePickerDialog(
      first: first,
      last: last,
      initialStart: initial.start,
      initialEnd: initial.end,
      range: true,
    ),
  );
}

/// A month grid in the Ethiopian calendar, with month and year choosers.
class EthiopianDatePickerDialog extends StatefulWidget {
  const EthiopianDatePickerDialog({
    super.key,
    required this.first,
    required this.last,
    required this.initialStart,
    required this.initialEnd,
    required this.range,
  });

  final DateTime first;
  final DateTime last;
  final DateTime initialStart;
  final DateTime initialEnd;
  final bool range;

  @override
  State<EthiopianDatePickerDialog> createState() =>
      _EthiopianDatePickerDialogState();
}

class _EthiopianDatePickerDialogState extends State<EthiopianDatePickerDialog> {
  late DateTime _first = DateUtils.dateOnly(widget.first);
  late DateTime _last = DateUtils.dateOnly(widget.last);
  late DateTime? _start = _clamp(widget.initialStart);
  late DateTime? _end = _clamp(widget.initialEnd);
  late int _year;
  late int _month;

  @override
  void initState() {
    super.initState();
    final shown = EthiopianDate.fromGregorian(_start ?? _last);
    _year = shown.year;
    _month = shown.month;
  }

  DateTime _clamp(DateTime day) {
    final d = DateUtils.dateOnly(day);
    if (d.isBefore(_first)) return _first;
    if (d.isAfter(_last)) return _last;
    return d;
  }

  EthiopianDate get _firstE => EthiopianDate.fromGregorian(_first);
  EthiopianDate get _lastE => EthiopianDate.fromGregorian(_last);

  /// The shown month as a number that sorts: year * 13 + month.
  int get _index => _year * 13 + _month;
  bool get _canGoBack => _index > _firstE.year * 13 + _firstE.month;
  bool get _canGoForward => _index < _lastE.year * 13 + _lastE.month;

  void _show(int index) {
    final lo = _firstE.year * 13 + _firstE.month;
    final hi = _lastE.year * 13 + _lastE.month;
    final clamped = index.clamp(lo, hi);
    setState(() {
      // Month 1..13 maps to index % 13 == 1..12, 0 (month 13).
      _year = (clamped - 1) ~/ 13;
      _month = (clamped - 1) % 13 + 1;
    });
  }

  void _tap(DateTime day) {
    setState(() {
      if (!widget.range) {
        _start = day;
        _end = day;
      } else if (_end != null) {
        // The range was complete: this tap starts a new one, and the next tap
        // closes it.
        _start = day;
        _end = null;
      } else if (day.isBefore(_start!)) {
        _start = day;
      } else {
        _end = day;
      }
    });
  }

  void _done() {
    final start = _start;
    if (start == null) return;
    Navigator.pop(context, DateTimeRange(start: start, end: _end ?? start));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final material = MaterialLocalizations.of(context);
    final weekdays = l10n.reportsWeekdaysShort.split(' ');
    final days = EthiopianDate.daysInMonth(_year, _month);
    final firstDay = EthiopianDate(_year, _month, 1).toGregorian();
    final blanks = firstDay.weekday - 1;
    final selectedLabel = _start == null
        ? ''
        : widget.range && _end != null && _end != _start
        ? '${formatDay(_start!)} – ${formatDay(_end!)}'
        : formatDay(_start!);
    final locale = KooLocalizations.current.localeName;
    final monthNames = ethiopianMonthNames[locale]!;
    final years = [
      for (var y = _firstE.year; y <= _lastE.year; y++) y,
    ];

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                selectedLabel,
                key: const ValueKey('ethiopian-picker-selected'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: ink,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  IconButton(
                    key: const ValueKey('ethiopian-picker-previous'),
                    tooltip: material.previousMonthTooltip,
                    onPressed: _canGoBack ? () => _show(_index - 1) : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    flex: 3,
                    child: DropdownButton<int>(
                      key: const ValueKey('ethiopian-picker-month'),
                      isExpanded: true,
                      underline: const SizedBox.shrink(),
                      value: _month,
                      items: [
                        for (var m = 1; m <= 13; m++)
                          DropdownMenuItem(
                            value: m,
                            child: Text(
                              monthNames[m - 1],
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (m) {
                        if (m != null) _show(_year * 13 + m);
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: DropdownButton<int>(
                      key: const ValueKey('ethiopian-picker-year'),
                      isExpanded: true,
                      underline: const SizedBox.shrink(),
                      value: _year,
                      items: [
                        for (final y in years)
                          DropdownMenuItem(value: y, child: Text('$y')),
                      ],
                      onChanged: (y) {
                        if (y != null) _show(y * 13 + _month);
                      },
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('ethiopian-picker-next'),
                    tooltip: material.nextMonthTooltip,
                    onPressed: _canGoForward ? () => _show(_index + 1) : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
              Row(
                children: [
                  for (final name in weekdays)
                    Expanded(
                      child: Center(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: muted, fontSize: 11),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              for (var row = 0; row < (blanks + days + 6) ~/ 7; row++)
                Row(
                  children: [
                    for (var col = 0; col < 7; col++)
                      Expanded(child: _cell(row * 7 + col - blanks + 1, days)),
                  ],
                ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(material.cancelButtonLabel),
                  ),
                  TextButton(
                    key: const ValueKey('ethiopian-picker-ok'),
                    onPressed: _start == null ? null : _done,
                    child: Text(material.okButtonLabel),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cell(int dayNumber, int daysInMonth) {
    if (dayNumber < 1 || dayNumber > daysInMonth) {
      return const SizedBox(height: 40);
    }
    final date = EthiopianDate(_year, _month, dayNumber).toGregorian();
    final allowed = !date.isBefore(_first) && !date.isAfter(_last);
    final isStart = _start != null && DateUtils.isSameDay(date, _start);
    final isEnd = _end != null && DateUtils.isSameDay(date, _end);
    final inside =
        _start != null &&
        _end != null &&
        date.isAfter(_start!) &&
        date.isBefore(_end!);
    final today = DateUtils.isSameDay(date, DateTime.now());
    final selected = isStart || isEnd;
    return Semantics(
      button: true,
      selected: selected,
      enabled: allowed,
      label: formatDay(date),
      child: InkWell(
        key: ValueKey('ethiopian-day-$dayNumber'),
        onTap: allowed ? () => _tap(date) : null,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected
                ? green
                : inside
                ? const Color(0xffdcefeb)
                : null,
            shape: selected ? BoxShape.circle : BoxShape.rectangle,
            border: today && !selected
                ? Border.all(color: green, width: 1.2)
                : null,
            borderRadius: selected ? null : BorderRadius.circular(20),
          ),
          child: Text(
            '$dayNumber',
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected
                  ? Colors.white
                  : allowed
                  ? ink
                  : const Color(0xffb7c0bd),
            ),
          ),
        ),
      ),
    );
  }
}
