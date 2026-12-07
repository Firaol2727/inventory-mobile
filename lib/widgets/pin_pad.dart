import 'dart:math';
import 'package:flutter/material.dart';
import '../core/app_lock.dart';
import '../l10n/l10n.dart';
import 'common.dart';

/// Numeric keypad with PIN dots.
///
/// With [fixedLength] the PIN is submitted automatically once that many digits
/// are entered (unlocking). Without it the user picks a length between
/// [AppLock.minLength] and [AppLock.maxLength] and taps [submitLabel].
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.onSubmit,
    this.fixedLength,
    this.enabled = true,
    this.error,
    this.submitLabel,
  });
  final Future<void> Function(String pin) onSubmit;
  final int? fixedLength;
  final bool enabled;
  final String? error;

  /// Defaults to the localized "Next".
  final String? submitLabel;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _pin = '';
  bool _busy = false;

  int get _maxLength => widget.fixedLength ?? AppLock.maxLength;
  bool get _canSubmit =>
      widget.fixedLength == null && _pin.length >= AppLock.minLength;

  void _add(String digit) {
    if (!widget.enabled || _busy || _pin.length >= _maxLength) return;
    setState(() => _pin += digit);
    if (widget.fixedLength != null && _pin.length == widget.fixedLength) {
      _submit();
    }
  }

  void _backspace() {
    if (_pin.isEmpty || _busy) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _submit() async {
    final pin = _pin;
    setState(() => _busy = true);
    try {
      await widget.onSubmit(pin);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _pin = '';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dots = widget.fixedLength ?? max(_pin.length, AppLock.minLength);
    final submitLabel = widget.submitLabel ?? context.l10n.next;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: context.l10n.lockDigitsEntered(_pin.length),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < dots; i++)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 7),
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < _pin.length ? green : Colors.transparent,
                    border: Border.all(color: green, width: 1.6),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: 40,
          child: Center(
            child: widget.error == null
                ? null
                : Text(
                    widget.error!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xffac5149),
                      fontSize: 13,
                    ),
                  ),
          ),
        ),
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [for (final d in row) _key(Text(d), () => _add(d))],
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _canSubmit
                ? _key(
                    Text(submitLabel, style: const TextStyle(fontSize: 15)),
                    _submit,
                    label: submitLabel,
                  )
                : const SizedBox(width: 88, height: 76),
            _key(const Text('0'), () => _add('0')),
            _key(
              const Icon(Icons.backspace_outlined, color: ink),
              _backspace,
              label: context.l10n.lockDeleteDigit,
            ),
          ],
        ),
      ],
    );
  }

  Widget _key(Widget child, VoidCallback onTap, {String? label}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    child: Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: widget.enabled ? onTap : null,
        customBorder: const CircleBorder(),
        child: Container(
          width: 72,
          height: 68,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
          ),
          child: DefaultTextStyle.merge(
            style: TextStyle(
              color: widget.enabled ? ink : muted,
              fontSize: 26,
              fontWeight: FontWeight.w600,
            ),
            child: child,
          ),
        ),
      ),
    ),
  );
}
