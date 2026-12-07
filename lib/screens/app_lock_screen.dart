import 'package:flutter/material.dart';
import '../core/app_lock.dart';
import '../l10n/l10n.dart';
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
      appBar: AppBar(title: Text(context.l10n.lockAppLockTitle)),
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
                  title: Text(
                    context.l10n.lockRequirePin,
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    lock.enabled
                        ? context.l10n.lockPinOn(lock.pinLength)
                        : context.l10n.lockOff,
                  ),
                  onChanged: (on) => on ? _turnOn(context) : _turnOff(context),
                ),
                if (lock.enabled)
                  ListTile(
                    leading: const Icon(Icons.password_rounded, color: green),
                    title: Text(context.l10n.lockChangePin),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _change(context),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            context.l10n.lockHelp,
            style: const TextStyle(color: muted, fontSize: 13, height: 1.45),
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
    if (saved == true && context.mounted) {
      showMessage(context, context.l10n.lockAppLockOn);
    }
  }

  Future<void> _turnOff(BuildContext context) async {
    if (!await _confirmCurrent(context, context.l10n.lockConfirmToTurnOff)) {
      return;
    }
    await lock.disable();
    if (context.mounted) showMessage(context, context.l10n.lockAppLockOff);
  }

  Future<void> _change(BuildContext context) async {
    if (!await _confirmCurrent(context, context.l10n.lockEnterCurrentPin)) {
      return;
    }
    if (!context.mounted) return;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => PinSetupScreen(lock: lock)),
    );
    if (saved == true && context.mounted) {
      showMessage(context, context.l10n.lockPinChanged);
    }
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
        _error = context.l10n.lockPinsDidNotMatch;
      });
      return;
    }
    await widget.lock.setPin(pin);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.lockSetPinTitle)),
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              _first == null
                  ? context.l10n.lockChoosePin(
                      AppLock.minLength,
                      AppLock.maxLength,
                    )
                  : context.l10n.lockEnterSameAgain,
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
            ? context.l10n.lockTooManyTries(wait.inSeconds + 1)
            : context.l10n.lockWrongPin;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.l10n.lockConfirmPinTitle)),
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
