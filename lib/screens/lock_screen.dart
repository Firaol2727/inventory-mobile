import 'dart:async';
import 'package:flutter/material.dart';
import '../core/app_lock.dart';
import '../core/app_state.dart';
import '../widgets/common.dart';
import '../widgets/pin_pad.dart';

/// Full-screen PIN prompt shown above the whole app while [AppLock.locked].
/// It sits outside the navigator, so open screens and forms keep their state.
class LockScreen extends StatefulWidget {
  const LockScreen({super.key, required this.lock, required this.state});
  final AppLock lock;
  final AppState state;

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String? _error;
  bool _confirmSignOut = false;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _startTickerIfWaiting();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _startTickerIfWaiting() {
    _ticker?.cancel();
    if (widget.lock.waitRemaining == Duration.zero) return;
    _ticker = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() {});
      if (widget.lock.waitRemaining == Duration.zero) timer.cancel();
    });
  }

  Future<void> _submit(String pin) async {
    final ok = await widget.lock.verify(pin);
    if (!mounted || ok) return;
    final waiting = widget.lock.waitRemaining > Duration.zero;
    setState(() {
      _error = waiting ? null : 'Wrong PIN. Try again.';
    });
    _startTickerIfWaiting();
  }

  @override
  Widget build(BuildContext context) {
    final wait = widget.lock.waitRemaining;
    final waiting = wait > Duration.zero;
    return Material(
      color: const Color(0xfff7f8f7),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: green,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.lock_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Koo is locked',
                  style: TextStyle(
                    color: ink,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.state.accountLabel == null
                      ? 'Enter your PIN'
                      : 'Enter your PIN for ${widget.state.accountLabel}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: muted),
                ),
                const SizedBox(height: 22),
                PinPad(
                  fixedLength: widget.lock.pinLength,
                  enabled: !waiting,
                  error: waiting
                      ? 'Too many wrong PINs. Try again in ${wait.inSeconds + 1}s.'
                      : _error,
                  onSubmit: _submit,
                ),
                const SizedBox(height: 10),
                if (!_confirmSignOut)
                  TextButton(
                    onPressed: () => setState(() => _confirmSignOut = true),
                    child: const Text('Forgot PIN? Sign out'),
                  )
                else ...[
                  const Text(
                    'Signing out removes the PIN. Sign in again with your account password.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: muted, fontSize: 13),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () =>
                            setState(() => _confirmSignOut = false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: widget.state.signOut,
                        child: const Text('Sign out'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
