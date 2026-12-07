import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../core/identity.dart';
import '../l10n/l10n.dart';
import '../widgets/common.dart';
import '../widgets/language_picker.dart';
import 'forgot_password_screen.dart';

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
      await widget.state.authenticate(
        identifier: _identifier.text,
        password: _password.text,
        register: _register,
        fullName: _name.text,
        shopName: _shopName.text,
      );
    } catch (_) {}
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
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: green,
                            borderRadius: BorderRadius.circular(19),
                          ),
                          child: const Icon(
                            Icons.storefront_rounded,
                            color: Colors.white,
                            size: 29,
                          ),
                        ),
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
                              prefixIcon: const Icon(Icons.badge_outlined),
                            ),
                            validator: (value) => (value ?? '').trim().isEmpty
                                ? l10n.authNameEmpty
                                : null,
                          ),
                          const SizedBox(height: 13),
                          TextFormField(
                            controller: _shopName,
                            textCapitalization: TextCapitalization.words,
                            decoration: InputDecoration(
                              labelText: l10n.authShopNameLabel,
                              prefixIcon: const Icon(Icons.storefront_outlined),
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
                            prefixIcon: const Icon(Icons.lock_outline_rounded),
                            suffixIcon: IconButton(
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
                                          builder: (_) => ForgotPasswordScreen(
                                            state: state,
                                            initialIdentifier: _identifier.text,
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
