import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/l10n/l10n.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_lock.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/secure_store.dart';
import 'package:koo/core/token_store.dart';
import 'package:koo/screens/lock_screen.dart';

String hex(List<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

void main() {
  late MemorySecureStore store;
  late DateTime now;
  AppLock newLock() => AppLock(
    store,
    clock: () => now,
    iterations: 50,
  ); // few rounds: fast tests

  setUp(() {
    store = MemorySecureStore();
    now = DateTime(2026, 12, 6, 12);
  });

  test('PBKDF2-HMAC-SHA256 matches the published test vector', () {
    // RFC 7914 §11 / common vector: P="password", S="salt", c=1, dkLen=32.
    expect(
      hex(AppLock.pbkdf2('password', 'salt'.codeUnits, 1)),
      '120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b',
    );
    expect(
      hex(AppLock.pbkdf2('password', 'salt'.codeUnits, 2)),
      'ae4d0c95af6b46d32d0adff928f06dd02a303f8ef3c251dfd6e2d85a95474c43',
    );
  });

  test('off by default; never stores the PIN itself', () async {
    final lock = newLock();
    await lock.load();
    expect(lock.enabled, isFalse);
    expect(lock.locked, isFalse);

    await lock.setPin('2468');
    expect(lock.enabled, isTrue);
    expect(store.values['app_lock_pin'], isNot(contains('2468')));
    expect(lock.pinLength, 4);
  });

  test('locks on start, unlocks only with the right PIN', () async {
    await newLock().setPin('123456');
    final lock = newLock();
    await lock.load(); // app restart
    expect(lock.locked, isTrue);
    expect(lock.pinLength, 6);
    expect(await lock.verify('654321'), isFalse);
    expect(lock.locked, isTrue);
    expect(await lock.verify('123456'), isTrue);
    expect(lock.locked, isFalse);
    expect(lock.failedAttempts, 0);
  });

  test('five wrong PINs force a wait that survives a restart', () async {
    await newLock().setPin('1111');
    var lock = newLock();
    await lock.load();
    for (var i = 0; i < 5; i++) {
      expect(await lock.verify('0000'), isFalse);
    }
    expect(lock.waitRemaining, const Duration(seconds: 30));
    // Even the right PIN is refused while waiting.
    expect(await lock.verify('1111'), isFalse);

    lock = newLock();
    await lock.load();
    expect(lock.waitRemaining, const Duration(seconds: 30));

    now = now.add(const Duration(seconds: 31));
    expect(await lock.verify('1111'), isTrue);
  });

  test('the wait doubles after each further five wrong PINs', () async {
    final lock = newLock();
    await lock.setPin('1111');
    for (var i = 0; i < 5; i++) {
      await lock.verify('0000');
    }
    now = now.add(const Duration(seconds: 31));
    for (var i = 0; i < 5; i++) {
      await lock.verify('0000');
    }
    expect(lock.waitRemaining, const Duration(seconds: 60));
  });

  test('locks again after 30 seconds in the background, not before', () async {
    final lock = newLock();
    await lock.setPin('1234');
    lock.appPaused();
    now = now.add(const Duration(seconds: 10));
    lock.appResumed();
    expect(lock.locked, isFalse);

    lock.appPaused();
    now = now.add(const Duration(seconds: 30));
    lock.appResumed();
    expect(lock.locked, isTrue);
  });

  test('turning off or signing out removes the PIN', () async {
    final lock = newLock();
    await lock.setPin('1234');
    await lock.disable();
    expect(lock.enabled, isFalse);
    expect(store.values, isEmpty);
  });

  test('rejects PINs that are too short, too long or not digits', () {
    expect(AppLock.isValidPin('123'), isFalse);
    expect(AppLock.isValidPin('123456789'), isFalse);
    expect(AppLock.isValidPin('12a4'), isFalse);
    expect(AppLock.isValidPin('1234'), isTrue);
    expect(AppLock.isValidPin('12345678'), isTrue);
  });

  testWidgets('lock screen unlocks with the PIN and shows wrong attempts', (
    tester,
  ) async {
    await newLock().setPin('2580');
    final lock = newLock();
    await tester.runAsync(lock.load);
    final state = AppState(ApiClient(baseUrl: 'http://localhost'), TokenStore())
      ..email = 'owner@example.com';
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: KooLocalizations.delegates,
        supportedLocales: KooLocalizations.supportedLocales,
        home: LockScreen(lock: lock, state: state),
      ),
    );
    expect(find.text('Koo is locked'), findsOneWidget);
    expect(find.text('Enter your PIN for owner@example.com'), findsOneWidget);

    Future<void> enter(String pin) async {
      for (final digit in pin.split('')) {
        await tester.tap(find.text(digit));
        await tester.pump();
      }
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
    }

    await enter('1111');
    expect(find.text('Wrong PIN. Try again.'), findsOneWidget);
    expect(lock.locked, isTrue);

    await enter('2580');
    expect(lock.locked, isFalse);
  });
}
