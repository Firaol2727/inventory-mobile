import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'secure_store.dart';

/// Optional local PIN that locks the Koo app on this device.
///
/// * The PIN is never stored: only a salted PBKDF2-HMAC-SHA256 hash, kept in
///   the Keystore/Keychain-backed [SecureStore].
/// * The app locks when it starts and when it comes back after being away for
///   [lockAfter] or longer.
/// * Repeated wrong PINs force a growing wait (kept across restarts).
/// * Signing out clears the PIN, so a forgotten PIN is recovered by signing in
///   again with the account password.
class AppLock extends ChangeNotifier {
  AppLock(this.store, {DateTime Function()? clock, this.iterations = 20000})
    : _now = clock ?? DateTime.now;

  final SecureStore store;
  final int iterations;
  final DateTime Function() _now;

  static const minLength = 4;
  static const maxLength = 8;
  static const lockAfter = Duration(seconds: 30);
  static const attemptsBeforeWait = 5;
  static const _pinKey = 'app_lock_pin';
  static const _attemptsKey = 'app_lock_attempts';

  Map<String, dynamic>? _record;
  bool locked = false;
  int failedAttempts = 0;
  DateTime? waitUntil;
  DateTime? _backgroundedAt;

  bool get enabled => _record != null;
  int get pinLength => (_record?['length'] as num?)?.toInt() ?? minLength;

  /// Time left before another PIN attempt is allowed (zero when allowed).
  Duration get waitRemaining {
    final until = waitUntil;
    if (until == null) return Duration.zero;
    final left = until.difference(_now());
    return left.isNegative ? Duration.zero : left;
  }

  static bool isValidPin(String pin) =>
      pin.length >= minLength &&
      pin.length <= maxLength &&
      RegExp(r'^\d+$').hasMatch(pin);

  /// Loads settings; locks immediately when a PIN is set (app start).
  Future<void> load() async {
    try {
      final raw = await store.read(_pinKey);
      _record = raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
      final attempts = await store.read(_attemptsKey);
      if (attempts != null) {
        final data = jsonDecode(attempts) as Map<String, dynamic>;
        failedAttempts = (data['count'] as num?)?.toInt() ?? 0;
        final until = data['until'] as String?;
        waitUntil = until == null ? null : DateTime.tryParse(until);
      }
    } catch (_) {
      // Unreadable storage: treat as no lock rather than locking the user out.
      _record = null;
    }
    locked = enabled;
    notifyListeners();
  }

  Future<void> setPin(String pin) async {
    if (!isValidPin(pin)) {
      throw ArgumentError('PIN must be $minLength–$maxLength digits');
    }
    final salt = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    final record = {
      'v': 1,
      'length': pin.length,
      'iterations': iterations,
      'salt': base64Encode(salt),
      'hash': base64Encode(pbkdf2(pin, salt, iterations)),
    };
    await store.write(_pinKey, jsonEncode(record));
    _record = record;
    locked = false;
    await _saveAttempts(0, null);
    notifyListeners();
  }

  /// Checks [pin] against the stored hash. Unlocks on success; counts failures.
  Future<bool> verify(String pin) async {
    final record = _record;
    if (record == null) return true;
    if (waitRemaining > Duration.zero) return false;
    final salt = base64Decode(record['salt'] as String);
    final expected = base64Decode(record['hash'] as String);
    final actual = pbkdf2(
      pin,
      salt,
      (record['iterations'] as num?)?.toInt() ?? iterations,
    );
    if (_constantTimeEquals(actual, expected)) {
      locked = false;
      await _saveAttempts(0, null);
      notifyListeners();
      return true;
    }
    final count = failedAttempts + 1;
    DateTime? until;
    if (count % attemptsBeforeWait == 0) {
      // 30s after 5 wrong PINs, then 60s, 120s ... up to 15 minutes.
      final rounds = count ~/ attemptsBeforeWait;
      final seconds = min(30 * pow(2, rounds - 1).toInt(), 15 * 60);
      until = _now().add(Duration(seconds: seconds));
    }
    await _saveAttempts(count, until);
    notifyListeners();
    return false;
  }

  /// Turns the lock off (caller must have confirmed the current PIN).
  Future<void> disable() async {
    await store.delete(_pinKey);
    await store.delete(_attemptsKey);
    _record = null;
    locked = false;
    failedAttempts = 0;
    waitUntil = null;
    notifyListeners();
  }

  /// Called on sign-out: the next account on this phone starts without a PIN.
  Future<void> clear() => disable();

  void appPaused() => _backgroundedAt ??= _now();

  void appResumed() {
    final since = _backgroundedAt;
    _backgroundedAt = null;
    if (enabled &&
        !locked &&
        since != null &&
        _now().difference(since) >= lockAfter) {
      locked = true;
      notifyListeners();
    }
  }

  Future<void> _saveAttempts(int count, DateTime? until) async {
    failedAttempts = count;
    waitUntil = until;
    if (count == 0) {
      await store.delete(_attemptsKey);
    } else {
      await store.write(
        _attemptsKey,
        jsonEncode({'count': count, 'until': until?.toIso8601String()}),
      );
    }
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  /// PBKDF2-HMAC-SHA256 with a 32-byte output (single block).
  @visibleForTesting
  static List<int> pbkdf2(String password, List<int> salt, int iterations) {
    final hmac = Hmac(sha256, utf8.encode(password));
    var block = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
    final result = List<int>.from(block);
    for (var i = 1; i < iterations; i++) {
      block = hmac.convert(block).bytes;
      for (var j = 0; j < result.length; j++) {
        result[j] ^= block[j];
      }
    }
    return result;
  }
}
