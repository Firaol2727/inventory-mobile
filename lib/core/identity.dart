/// People sign in with a phone number or an email, typed into one field.
/// The server does the real check; these give quick feedback in the form.
library;

final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
final _phoneChars = RegExp(r'^\+?[\d\s\-().]+$');

bool looksLikeEmail(String value) => value.contains('@');

bool isValidEmail(String value) => _email.hasMatch(value.trim());

/// Accepts Ethiopian numbers (0911 223 344, 911223344, +251 911 223 344)
/// and other countries' numbers that start with +.
bool isValidPhone(String value) {
  final trimmed = value.trim();
  if (!_phoneChars.hasMatch(trimmed)) return false;
  final digits = trimmed.replaceAll(RegExp(r'\D'), '');
  if (RegExp(r'^(?:251|0)?[79]\d{8}$').hasMatch(digits)) return true;
  return trimmed.startsWith('+') && RegExp(r'^[1-9]\d{7,14}$').hasMatch(digits);
}

/// Form validator for a "Phone or email" field.
String? validateIdentifier(String? value) {
  final text = (value ?? '').trim();
  if (text.isEmpty) return 'Enter your phone number or email';
  if (looksLikeEmail(text)) {
    return isValidEmail(text) ? null : 'Enter a valid email address';
  }
  return isValidPhone(text)
      ? null
      : 'Enter a valid phone number, like 0911 223 344';
}

/// What to call an account on screen: name, else email, else phone.
String accountLabel(Map? user, {String fallback = ''}) {
  if (user == null) return fallback;
  for (final key in ['fullName', 'email', 'phone']) {
    final value = '${user[key] ?? ''}'.trim();
    if (value.isNotEmpty) return value;
  }
  return fallback;
}

/// The sign-in contact(s) of an account, e.g. "0911… · a@b.com".
String contactLine(Map? user) => [
  '${user?['phone'] ?? ''}'.trim(),
  '${user?['email'] ?? ''}'.trim(),
].where((value) => value.isNotEmpty).join(' · ');
