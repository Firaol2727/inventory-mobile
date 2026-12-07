import 'dart:async';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// A push notification as the app sees it.
class PushNote {
  const PushNote({this.title, this.body, this.data = const {}});
  final String? title;
  final String? body;

  /// Extra values from the server, e.g. {'type': 'sale', 'shopId': ...}.
  final Map<String, String> data;
}

/// Push notifications on this phone (Firebase Cloud Messaging in the app,
/// a fake in tests).
abstract class PushMessaging {
  /// 'android' or 'ios', as the server expects.
  String get platform;

  /// Asks to show notifications (Android 13+). Returns whether they may show.
  Future<bool> requestPermission();

  /// This phone's address for notifications, or null when unavailable.
  Future<String?> token();

  /// Makes the current address stop working (on sign-out).
  Future<void> deleteToken();

  /// A new address replaced the old one.
  Stream<String> get tokenRefreshes;

  /// Notifications that arrive while Koo is open (the phone shows none then).
  Stream<PushNote> get received;

  /// Notifications tapped while Koo was in the background.
  Stream<PushNote> get opened;

  /// The notification that opened Koo from closed, if any.
  Future<PushNote?> launchNote();
}

/// Firebase Cloud Messaging. Android only for now (iOS has no Firebase
/// configuration yet); elsewhere it quietly does nothing.
class FirebasePushMessaging implements PushMessaging {
  Future<bool>? _ready;

  /// Starts Firebase once; false when push isn't available on this phone.
  Future<bool> _start() => _ready ??= () async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      await Firebase.initializeApp();
      return true;
    } catch (error) {
      debugPrint('Koo push: Firebase did not start: $error');
      return false;
    }
  }();

  @override
  String get platform => !kIsWeb && Platform.isIOS ? 'ios' : 'android';

  @override
  Future<bool> requestPermission() async {
    if (!await _start()) return false;
    final settings = await FirebaseMessaging.instance.requestPermission();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  Future<String?> token() async {
    if (!await _start()) return null;
    return FirebaseMessaging.instance.getToken();
  }

  @override
  Future<void> deleteToken() async {
    if (!await _start()) return;
    await FirebaseMessaging.instance.deleteToken();
  }

  @override
  Stream<String> get tokenRefreshes =>
      _after(() => FirebaseMessaging.instance.onTokenRefresh);

  @override
  Stream<PushNote> get received =>
      _after(() => FirebaseMessaging.onMessage.map(_note));

  @override
  Stream<PushNote> get opened =>
      _after(() => FirebaseMessaging.onMessageOpenedApp.map(_note));

  @override
  Future<PushNote?> launchNote() async {
    if (!await _start()) return null;
    final message = await FirebaseMessaging.instance.getInitialMessage();
    return message == null ? null : _note(message);
  }

  /// A Firebase stream once Firebase has started (empty when it can't).
  Stream<T> _after<T>(Stream<T> Function() stream) async* {
    if (await _start()) yield* stream();
  }

  static PushNote _note(RemoteMessage message) => PushNote(
    title: message.notification?.title,
    body: message.notification?.body,
    data: {
      for (final entry in message.data.entries) entry.key: '${entry.value}',
    },
  );
}
