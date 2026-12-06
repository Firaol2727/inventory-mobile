import 'package:flutter/material.dart';
import '../core/app_lock.dart';
import '../widgets/common.dart';
import '../widgets/pin_pad.dart';

/// Settings for the optional app-lock PIN: turn on, change, turn off.
class AppLockScreen extends StatelessWidget {
  const AppLockScreen({super.key, required this.lock});
  final AppLock lock;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: lock,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text('App lock')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          SurfaceCard(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  value: lock.enabled,
                  activeThumbColor: green,
                  title: const Text(
                    'Require a PIN to open Koo',
                    style: TextStyle(color: ink, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    lock.enabled
                        ? '${lock.pinLength}-digit PIN is on'
                        : 'Off — anyone with this phone can open Koo',
                  ),
                  onChanged: (on) => on ? _turnOn(context) : _turnOff(context),
                ),
                if (lock.enabled)
                  ListTile(
                    leading: const Icon(Icons.password_rounded, color: green),
                    title: const Text('Change PIN'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _change(context),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'The PIN only protects Koo on this phone. Koo locks when it opens '
            'and when you come back after 30 seconds away.\n\n'
            'Forgot your PIN? Choose "Forgot PIN? Sign out" on the lock '
            'screen and sign in again with your account password. Signing out '
            'always removes the PIN.',
            style: TextStyle(color: muted, fontSize: 13, height: 1.45),
          ),
        ],
      ),
    ),
  );

  Future<void> _turnOn(BuildContext context) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PinSetupScreen(lock: lock)),
    );
    if (saved == true && context.mounted) showMessage(context, 'App lock on');
  }

  Future<void> _turnOff(BuildContext context) async {
    if (!await _confirmCurrent(
      context,
      'Enter your PIN to turn off app lock',
    )) {
      return;
    }
    await lock.disable();
    if (context.mounted) showMessage(context, 'App lock off');
  }

  Future<void> _change(BuildContext context) async {
    if (!await _confirmCurrent(context, 'Enter your current PIN')) return;
    if (!context.mounted) return;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PinSetupScreen(lock: lock)),
    );
    if (saved == true && context.mounted) showMessage(context, 'PIN changed');
  }

  Future<bool> _confirmCurrent(BuildContext context, String title) async =>
      await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (_) => PinConfirmScreen(lock: lock, title: title),
        ),
      ) ==
      true;
}

/// Two steps: choose a new PIN, then enter it again.
class PinSetupScreen extends StatefulWidget {
  const PinSetupScreen({super.key, required this.lock});
  final AppLock lock;
  @override
  State<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends State<PinSetupScreen> {
  String? _first;
  String? _error;

  Future<void> _submit(String pin) async {
    if (_first == null) {
      setState(() {
        _first = pin;
        _error = null;
      });
      return;
    }
    if (pin != _first) {
      setState(() {
        _first = null;
        _error = "The PINs didn't match. Choose a PIN again.";
      });
      return;
    }
    await widget.lock.setPin(pin);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Set a PIN')),
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              _first == null
                  ? 'Choose a ${AppLock.minLength}–${AppLock.maxLength} digit PIN'
                  : 'Enter the same PIN again',
              style: const TextStyle(
                color: ink,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 22),
            PinPad(
              key: ValueKey(_first == null ? 'first' : 'confirm'),
              fixedLength: _first?.length,
              error: _error,
              onSubmit: _submit,
            ),
          ],
        ),
      ),
    ),
  );
}

/// Asks for the current PIN; pops true when it is correct.
class PinConfirmScreen extends StatefulWidget {
  const PinConfirmScreen({super.key, required this.lock, required this.title});
  final AppLock lock;
  final String title;
  @override
  State<PinConfirmScreen> createState() => _PinConfirmScreenState();
}

class _PinConfirmScreenState extends State<PinConfirmScreen> {
  String? _error;

  Future<void> _submit(String pin) async {
    if (await widget.lock.verify(pin)) {
      if (mounted) Navigator.pop(context, true);
      return;
    }
    final wait = widget.lock.waitRemaining;
    if (mounted) {
      setState(() {
        _error = wait > Duration.zero
            ? 'Too many wrong PINs. Try again in ${wait.inSeconds + 1}s.'
            : 'Wrong PIN. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Confirm PIN')),
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ink,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 22),
            PinPad(
              fixedLength: widget.lock.pinLength,
              error: _error,
              onSubmit: _submit,
            ),
          ],
        ),
      ),
    ),
  );
}
