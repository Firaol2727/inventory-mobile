import 'package:flutter/services.dart';

class TokenStore {
  static const _channel = MethodChannel('shop_inventory/secure_storage');
  Future<String?> read() => _channel.invokeMethod<String>('readToken');
  Future<void> write(String token) =>
      _channel.invokeMethod<void>('writeToken', token);
  Future<void> delete() => _channel.invokeMethod<void>('deleteToken');
}
