import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/api_client.dart';
import '../core/app_state.dart';
import '../core/identity.dart';
import '../widgets/common.dart';

/// Two short steps: send a code to your phone (SMS) or email, then enter the
/// code and a new password. On success the user is signed straight in.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    required this.state,
    this.initialIdentifier = '',
  });
  final AppState state;
  final String initialIdentifier;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const resendAfter = 60;

  final _identifierForm = GlobalKey<FormState>();
  final _resetForm = GlobalKey<FormState>();
  late final TextEditingController _identifier;
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _codeSent = false;
  bool _busy = false;
  bool _obscure = true;
  String? _error;
  String? _info;
  int _resendIn = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _identifier = TextEditingController(text: widget.initialIdentifier.trim());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _identifier.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  void _startResendTimer() {
    _timer?.cancel();
    setState(() => _resendIn = resendAfter);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() => _resendIn--);
      if (_resendIn <= 0) timer.cancel();
    });
  }

  Future<void> _run(Future<void> Function() task) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await task();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendCode() async {
    if (!_identifierForm.currentState!.validate()) return;
    await _run(() async {
      final result =
          await widget.state.api.post('/auth/password/forgot', {
                'identifier': _identifier.text.trim(),
              })
              as Map;
      if (!mounted) return;
      setState(() {
        _codeSent = true;
        _info =
            '${result['message'] ?? 'Check your messages for a 6-digit code.'}';
      });
      _startResendTimer();
    });
  }

  Future<void> _resetPassword() async {
    if (!_resetForm.currentState!.validate()) return;
    await _run(() async {
      await widget.state.api.post('/auth/password/reset', {
        'identifier': _identifier.text.trim(),
        'code': _code.text.trim(),
        'password': _password.text,
      });
      // Sign straight in with the new password.
      await widget.state.authenticate(
        identifier: _identifier.text,
        password: _password.text,
        register: false,
      );
      if (!mounted) return;
      showMessage(context, 'Password changed');
      Navigator.of(context).popUntil((route) => route.isFirst);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Reset password')),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(26, 8, 26, 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: _codeSent ? _resetStep() : _identifierStep(),
          ),
        ),
      ),
    ),
  );

  Widget _heading(String title, String text) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          letterSpacing: -.6,
          color: ink,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        text,
        style: const TextStyle(color: muted, height: 1.5, fontSize: 15),
      ),
      const SizedBox(height: 24),
    ],
  );

  Widget _errorBox() => _error == null
      ? const SizedBox.shrink()
      : Container(
          width: double.infinity,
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
        );

  bool get _byPhone => !looksLikeEmail(_identifier.text);

  Widget _identifierStep() => Form(
    key: _identifierForm,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _heading(
          'Forgot your password?',
          'Enter the phone number or email you sign in with. We’ll send you a 6-digit code by SMS or email.',
        ),
        TextFormField(
          controller: _identifier,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          autofillHints: const [
            AutofillHints.username,
            AutofillHints.telephoneNumber,
            AutofillHints.email,
          ],
          textInputAction: TextInputAction.send,
          decoration: const InputDecoration(
            labelText: 'Phone or email',
            hintText: '0911 223 344 or name@example.com',
            prefixIcon: Icon(Icons.person_outline_rounded),
          ),
          validator: validateIdentifier,
          onFieldSubmitted: (_) => _sendCode(),
        ),
        _errorBox(),
        const SizedBox(height: 20),
        PrimaryButton(
          label: 'Send code',
          icon: Icons.send_rounded,
          loading: _busy,
          onPressed: _sendCode,
        ),
      ],
    ),
  );

  Widget _resetStep() => Form(
    key: _resetForm,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _heading(
          _byPhone ? 'Check your phone' : 'Check your email',
          'Enter the code we sent to ${_identifier.text.trim()} and choose a new password.',
        ),
        if (_info != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text(
              _info!,
              style: const TextStyle(color: muted, fontSize: 13, height: 1.4),
            ),
          ),
        TextFormField(
          controller: _code,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          style: const TextStyle(
            fontSize: 22,
            letterSpacing: 6,
            fontWeight: FontWeight.w700,
          ),
          decoration: const InputDecoration(
            labelText: '6-digit code',
            prefixIcon: Icon(Icons.pin_outlined),
          ),
          validator: (value) => RegExp(r'^\d{6}$').hasMatch(value ?? '')
              ? null
              : 'Enter the 6 digits we sent you',
        ),
        const SizedBox(height: 13),
        TextFormField(
          controller: _password,
          obscureText: _obscure,
          autofillHints: const [AutofillHints.newPassword],
          decoration: InputDecoration(
            labelText: 'New password',
            helperText: 'At least 10 characters',
            prefixIcon: const Icon(Icons.lock_outline_rounded),
            suffixIcon: IconButton(
              tooltip: _obscure ? 'Show password' : 'Hide password',
              onPressed: () => setState(() => _obscure = !_obscure),
              icon: Icon(
                _obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
          validator: (value) => (value ?? '').length < 10
              ? 'Use at least 10 characters'
              : (value ?? '').length > 128
              ? 'Use at most 128 characters'
              : null,
          onFieldSubmitted: (_) => _resetPassword(),
        ),
        _errorBox(),
        const SizedBox(height: 20),
        PrimaryButton(
          label: 'Set new password',
          icon: Icons.check_rounded,
          loading: _busy,
          onPressed: _resetPassword,
        ),
        const SizedBox(height: 10),
        // Wrap, not Row: with large text the two links go on separate lines.
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            TextButton(
              onPressed: _busy || _resendIn > 0 ? null : _sendCode,
              child: Text(
                _resendIn > 0
                    ? 'Send a new code in ${_resendIn}s'
                    : 'Send a new code',
              ),
            ),
            TextButton(
              onPressed: _busy
                  ? null
                  : () => setState(() {
                      _codeSent = false;
                      _error = null;
                      _code.clear();
                      _timer?.cancel();
                      _resendIn = 0;
                    }),
              child: Text(_byPhone ? 'Change phone' : 'Change email'),
            ),
          ],
        ),
      ],
    ),
  );
}
