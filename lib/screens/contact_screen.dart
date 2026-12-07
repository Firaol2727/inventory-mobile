import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/app_state.dart';
import '../core/identity.dart';
import '../widgets/common.dart';

/// Lets people add the phone number or email they don't have yet (or change
/// either). Both can be used to sign in and to get a password reset code.
class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key, required this.state});
  final AppState state;

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _phone;
  late final TextEditingController _email;
  final _password = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _phone = TextEditingController(text: widget.state.phone ?? '');
    _email = TextEditingController(text: widget.state.email ?? '');
  }

  @override
  void dispose() {
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.state.updateContact(
        phone: _phone.text.trim(),
        email: _email.text.trim(),
        currentPassword: _password.text,
      );
      if (!mounted) return;
      showMessage(context, 'Sign-in details saved');
      Navigator.pop(context);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sign-in details')),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 24),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'You can sign in with either one. Reset codes go by SMS to your phone or by email.',
                style: TextStyle(color: muted, height: 1.5, fontSize: 14),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  hintText: '0911 223 344',
                  prefixIcon: Icon(Icons.phone_iphone_rounded),
                ),
                validator: (value) {
                  final text = (value ?? '').trim();
                  if (text.isEmpty) {
                    return _email.text.trim().isEmpty
                        ? 'Keep a phone number or an email'
                        : null;
                  }
                  return isValidPhone(text)
                      ? null
                      : 'Enter a valid phone number, like 0911 223 344';
                },
              ),
              const SizedBox(height: 13),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
                validator: (value) {
                  final text = (value ?? '').trim();
                  if (text.isEmpty) return null;
                  return isValidEmail(text)
                      ? null
                      : 'Enter a valid email address';
                },
              ),
              const SizedBox(height: 22),
              TextFormField(
                controller: _password,
                obscureText: _obscure,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(
                  labelText: 'Current password',
                  helperText: 'Needed to change how you sign in',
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
                validator: (value) => (value ?? '').isEmpty
                    ? 'Enter your current password'
                    : null,
                onFieldSubmitted: (_) => _save(),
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
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Save',
                icon: Icons.check_rounded,
                loading: _busy,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
