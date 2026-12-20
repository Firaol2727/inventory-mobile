import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../core/api_client.dart';
import '../core/app_state.dart';
import '../l10n/l10n.dart';
import '../widgets/app_date_picker.dart';
import '../widgets/common.dart';

/// Longest period one export may cover, counting the first and the last day.
/// The server enforces the same limit.
const exportMaxDays = 31;

/// Number of calendar days from [from] to [to], both included.
int exportDayCount(DateTime from, DateTime to) =>
    DateUtils.dateOnly(to).difference(DateUtils.dateOnly(from)).inDays + 1;

/// Latest end date allowed for a period starting on [from]: 30 days later,
/// but never after [today].
DateTime exportLastDay(DateTime from, DateTime today) {
  final limit = DateUtils.addDaysToDate(
    DateUtils.dateOnly(from),
    exportMaxDays - 1,
  );
  final day = DateUtils.dateOnly(today);
  return limit.isAfter(day) ? day : limit;
}

/// Lets a shop owner pick up to a month and download the shop's sales and
/// purchases as an Excel file, then share or save it.
class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key, required this.state, this.today});
  final AppState state;

  /// For tests; defaults to now.
  final DateTime? today;

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  late DateTime _today;
  late DateTime _from;
  late DateTime _to;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _today = DateUtils.dateOnly(widget.today ?? DateTime.now());
    _thisMonth();
  }

  // "This month" and "last month" follow the calendar on screen: Ethiopian
  // months in Amharic and Afaan Oromo, Gregorian months in English.
  void _thisMonth() {
    _from = monthStartOf(_today);
    _to = _today;
  }

  void _lastMonth() {
    _from = previousMonthStartOf(_today);
    _to = DateUtils.addDaysToDate(monthStartOf(_today), -1);
  }

  void _last7Days() {
    _from = DateUtils.addDaysToDate(_today, -6);
    _to = _today;
  }

  bool get _valid =>
      !_to.isBefore(_from) && exportDayCount(_from, _to) <= exportMaxDays;

  String _day(DateTime date) => formatDay(date);

  Future<void> _pickFrom() async {
    final picked = await pickDate(
      context,
      initial: _from,
      first: DateTime(_today.year - 5),
      last: _today,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _from = picked;
      _error = null;
      // Keep the end date inside the allowed month.
      final last = exportLastDay(picked, _today);
      if (_to.isBefore(picked) || _to.isAfter(last)) _to = last;
    });
  }

  Future<void> _pickTo() async {
    final last = exportLastDay(_from, _today);
    final picked = await pickDate(
      context,
      initial: _to.isAfter(last) ? last : _to,
      first: _from,
      last: last,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _to = picked;
      _error = null;
    });
  }

  Future<void> _download() async {
    if (!_valid) {
      setState(() => _error = context.l10n.exportTooLong);
      return;
    }
    final l10n = context.l10n;
    final from = _day(_from);
    final to = _day(_to);
    final box = context.findRenderObject() as RenderBox?;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final bytes = await widget.state.downloadSalesWorkbook(_from, _to);
      String iso(DateTime d) => d.toIso8601String().substring(0, 10);
      final directory = await getTemporaryDirectory();
      final file = File(
        '${directory.path}/Koo-sales-purchases-${iso(_from)}-to-${iso(_to)}.xlsx',
      );
      await file.writeAsBytes(bytes, flush: true);
      await SharePlus.instance.share(
        ShareParams(
          files: [
            XFile(
              file.path,
              mimeType:
                  'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            ),
          ],
          text: l10n.exportShareText(from, to),
          subject: l10n.exportShareText(from, to),
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final days = exportDayCount(_from, _to);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.exportTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
          children: [
            Text(
              l10n.exportIntro,
              style: const TextStyle(color: muted, height: 1.5, fontSize: 14),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (label, apply) in [
                  (l10n.exportThisMonth, _thisMonth),
                  (l10n.exportLastMonth, _lastMonth),
                  (l10n.exportLast7Days, _last7Days),
                ])
                  ActionChip(
                    label: Text(label),
                    onPressed: _busy
                        ? null
                        : () => setState(() {
                            apply();
                            _error = null;
                          }),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            SurfaceCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _DateRow(
                    key: const ValueKey('export-from'),
                    label: l10n.exportFrom,
                    value: _day(_from),
                    onTap: _busy ? null : _pickFrom,
                  ),
                  const Divider(height: 1, color: line),
                  _DateRow(
                    key: const ValueKey('export-to'),
                    label: l10n.exportTo,
                    value: _day(_to),
                    onTap: _busy ? null : _pickTo,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _valid ? l10n.exportDays(days) : l10n.exportTooLong,
              style: TextStyle(
                color: _valid ? muted : const Color(0xffa63f39),
                fontSize: 12.5,
              ),
            ),
            if (_error != null)
              Container(
                margin: const EdgeInsets.only(top: 14),
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: const Color(0xffffefed),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: Color(0xffa63f39),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ),
            const SizedBox(height: 22),
            PrimaryButton(
              key: const ValueKey('export-download'),
              label: l10n.exportButton,
              icon: Icons.download_rounded,
              loading: _busy,
              onPressed: _valid ? _download : null,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.exportOfflineNote,
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateRow extends StatelessWidget {
  const _DateRow({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });
  final String label, value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    leading: const Icon(Icons.calendar_today_rounded, color: green, size: 20),
    title: Text(label, style: const TextStyle(color: muted, fontSize: 13)),
    subtitle: Text(
      value,
      style: const TextStyle(
        color: ink,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    ),
    trailing: const Icon(Icons.edit_calendar_rounded, color: muted, size: 20),
  );
}
