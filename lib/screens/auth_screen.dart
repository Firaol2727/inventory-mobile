import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/app_state.dart';
import '../core/identity.dart';
import '../l10n/l10n.dart';
import '../widgets/common.dart';
import '../widgets/koo_logo.dart';
import '../widgets/language_picker.dart';
import 'forgot_password_screen.dart';
import 'legal_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.state});
  final AppState state;
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _identifier = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  final _shopName = TextEditingController();
  bool _register = false;
  bool _obscure = true;

  /// Set after a sign-up starts: the Telegram link to open, shown instead of the form.
  Uri? _signupLink;
  String? _signupMessage;

  @override
  void dispose() {
    _identifier.dispose();
    _password.dispose();
    _name.dispose();
    _shopName.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    try {
      final link = await widget.state.authenticate(
        identifier: _identifier.text,
        password: _password.text,
        register: _register,
        fullName: _name.text,
        shopName: _shopName.text,
      );
      if (link != null && mounted) {
        setState(() {
          _signupLink = link;
          _signupMessage = null;
        });
      }
    } catch (_) {}
  }

  /// After the person pressed Start in the bot: signs in with the same details. The account only
  /// exists once the bot has received Start, so an early tap gets a clear message instead of an error.
  Future<void> _checkSignup() async {
    try {
      await widget.state.authenticate(
        identifier: _identifier.text,
        password: _password.text,
        register: false,
      );
    } catch (_) {
      if (mounted) {
        setState(() => _signupMessage = context.l10n.signupWaiting);
      }
    }
  }

  Widget _telegramStep(BuildContext context) {
    final l10n = context.l10n;
    final state = widget.state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.send_rounded, size: 44, color: green),
        const SizedBox(height: 22),
        Text(
          l10n.signupTelegramTitle,
          style: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w800,
            letterSpacing: -.6,
            color: ink,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.signupTelegramBody,
          style: const TextStyle(color: muted, height: 1.5, fontSize: 15),
        ),
        const SizedBox(height: 22),
        PrimaryButton(
          label: l10n.signupOpenTelegram,
          icon: Icons.open_in_new_rounded,
          onPressed: () =>
              launchUrl(_signupLink!, mode: LaunchMode.externalApplication),
        ),
        const SizedBox(height: 13),
        PrimaryButton(
          label: l10n.signupCheckButton,
          icon: Icons.check_rounded,
          loading: state.busy,
          onPressed: _checkSignup,
        ),
        if (_signupMessage != null) ...[
          const SizedBox(height: 14),
          Text(
            _signupMessage!,
            style: const TextStyle(color: Color(0xffa63f39), height: 1.4),
          ),
        ],
        const SizedBox(height: 10),
        Center(
          child: TextButton(
            onPressed: state.busy
                ? null
                : () => setState(() {
                    _signupLink = null;
                    _signupMessage = null;
                  }),
            child: Text(l10n.signupBackToForm),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 26,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: _signupLink != null
                      ? _telegramStep(context)
                      : Form(
                          key: _form,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const KooLogo(size: 58),
                              const SizedBox(height: 30),
                              Text(
                                _register
                                    ? l10n.authTitleRegister
                                    : l10n.authTitleSignIn,
                                style: const TextStyle(
                                  fontSize: 31,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -.8,
                                  color: ink,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _register
                                    ? l10n.authSubtitleRegister
                                    : l10n.authSubtitleSignIn,
                                style: const TextStyle(
                                  color: muted,
                                  height: 1.5,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 27),
                              if (_register) ...[
                                TextFormField(
                                  controller: _name,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: InputDecoration(
                                    labelText: l10n.authNameLabel,
                                    prefixIcon: const Icon(
                                      Icons.badge_outlined,
                                    ),
                                  ),
                                  validator: (value) =>
                                      (value ?? '').trim().isEmpty
                                      ? l10n.authNameEmpty
                                      : null,
                                ),
                                const SizedBox(height: 13),
                                TextFormField(
                                  controller: _shopName,
                                  textCapitalization: TextCapitalization.words,
                                  decoration: InputDecoration(
                                    labelText: l10n.authShopNameLabel,
                                    prefixIcon: const Icon(
                                      Icons.storefront_outlined,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 13),
                              ],
                              TextFormField(
                                controller: _identifier,
                                keyboardType: TextInputType.emailAddress,
                                autocorrect: false,
                                autofillHints: const [
                                  AutofillHints.username,
                                  AutofillHints.telephoneNumber,
                                  AutofillHints.email,
                                ],
                                decoration: InputDecoration(
                                  labelText: l10n.authIdentifierLabel,
                                  hintText: l10n.authIdentifierHint,
                                  helperText: _register
                                      ? l10n.authIdentifierHelperRegister
                                      : null,
                                  prefixIcon: const Icon(
                                    Icons.person_outline_rounded,
                                  ),
                                ),
                                validator: validateIdentifier,
                              ),
                              const SizedBox(height: 13),
                              TextFormField(
                                controller: _password,
                                obscureText: _obscure,
                                autofillHints: [
                                  _register
                                      ? AutofillHints.newPassword
                                      : AutofillHints.password,
                                ],
                                decoration: InputDecoration(
                                  labelText: l10n.authPasswordLabel,
                                  prefixIcon: const Icon(
                                    Icons.lock_outline_rounded,
                                  ),
                                  suffixIcon: IconButton(
                                    tooltip: _obscure
                                        ? l10n.showPassword
                                        : l10n.hidePassword,
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                    icon: Icon(
                                      _obscure
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                                validator: (value) => (value ?? '').length < 10
                                    ? l10n.authPasswordTooShort
                                    : null,
                                onFieldSubmitted: (_) => _submit(),
                              ),
                              if (!_register)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: state.busy
                                        ? null
                                        : () {
                                            state.clearError();
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    ForgotPasswordScreen(
                                                      state: state,
                                                      initialIdentifier:
                                                          _identifier.text,
                                                    ),
                                              ),
                                            );
                                          },
                                    child: Text(l10n.authForgotPassword),
                                  ),
                                ),
                              if (state.error != null) ...[
                                const SizedBox(height: 14),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(13),
                                  decoration: BoxDecoration(
                                    color: const Color(0xffffefed),
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: Text(
                                    state.error!,
                                    style: const TextStyle(
                                      color: Color(0xffa63f39),
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 20),
                              PrimaryButton(
                                label: _register
                                    ? l10n.authCreateAccountButton
                                    : l10n.authSignInButton,
                                icon: _register
                                    ? Icons.arrow_forward_rounded
                                    : Icons.login_rounded,
                                loading: state.busy,
                                onPressed: _submit,
                              ),
                              const SizedBox(height: 15),
                              Center(
                                child: TextButton(
                                  onPressed: state.busy
                                      ? null
                                      : () => setState(() {
                                          _register = !_register;
                                          state.clearError();
                                        }),
                                  child: Text(
                                    _register
                                        ? l10n.authSwitchToSignIn
                                        : l10n.authSwitchToRegister,
                                    style: const TextStyle(
                                      color: green,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              if (_register)
                                Padding(
                                  padding: const EdgeInsets.only(top: 5),
                                  child: Text(
                                    l10n.authFreeTrialNote,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              if (_register) ...[
                                const SizedBox(height: 14),
                                Text(
                                  l10n.authLegalNotice,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: muted,
                                    fontSize: 12,
                                    height: 1.45,
                                  ),
                                ),
                                Center(
                                  child: TextButton(
                                    key: const ValueKey('auth-legal'),
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const LegalScreen(),
                                      ),
                                    ),
                                    child: Text(l10n.authLegalRead),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                ),
              ),
            ),
            // Choose the language before signing in.
            Positioned(top: 4, right: 8, child: LanguageButton(state: state)),
          ],
        ),
      ),
    );
  }
}
