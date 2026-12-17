import 'dart:convert';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/token_store.dart';

// Plain tests with a real local HTTP server. Kept apart from widget tests,
// whose test binding replaces HttpClient with one that always answers 400.

class _MemoryTokens extends TokenStore {
  String? token;
  @override
  Future<String?> read() async => token;
  @override
  Future<void> write(String value) async => token = value;
  @override
  Future<void> delete() async => token = null;
}

/// A local server that answers each request with [handler].
Future<HttpServer> _server(
  Future<void> Function(HttpRequest request) handler,
) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  server.listen(handler);
  return server;
}

AppState _owner(String baseUrl) =>
    AppState(ApiClient(baseUrl: baseUrl)..token = 't', _MemoryTokens())
      ..role = 'OWNER'
      ..shops = [
        {'id': 's1', 'name': 'Piassa store', 'role': 'OWNER'},
      ];

void main() {
  group('Excel export', () {
    test('asks the server for the period and returns the file', () async {
      Uri? asked;
      final server = await _server((request) async {
        asked = request.uri;
        request.response
          ..statusCode = 200
          ..headers.contentType = ContentType.binary
          ..add([0x50, 0x4b, 3, 4]);
        await request.response.close();
      });
      addTearDown(() => server.close(force: true));
      final state = AppState(
        ApiClient(baseUrl: 'http://127.0.0.1:${server.port}/api/v1')
          ..token = 't',
        _MemoryTokens(),
      )..locale.value = const Locale('am');
      final bytes = await state.downloadSalesWorkbook(
        DateTime(2026, 12, 1),
        DateTime(2026, 12, 31),
      );
      expect(bytes, [0x50, 0x4b, 3, 4]);
      expect(asked!.path, '/api/v1/reports/export');
      expect(asked!.queryParameters['from'], '2026-12-01');
      expect(asked!.queryParameters['to'], '2026-12-31');
      expect(asked!.queryParameters['lang'], 'am');
    });

    test('shows the server message when it refuses', () async {
      final server = await _server((request) async {
        request.response
          ..statusCode = 400
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode({'message': 'Choose a period of at most 31 days'}),
          );
        await request.response.close();
      });
      addTearDown(() => server.close(force: true));
      final api = ApiClient(baseUrl: 'http://127.0.0.1:${server.port}');
      await expectLater(
        api.download('/reports/export'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.message,
            'message',
            'Choose a period of at most 31 days',
          ),
        ),
      );
    });
  });

  group('Delete account', () {
    test('sends the password and signs out', () async {
      Map<String, dynamic>? body;
      String? path;
      final server = await _server((request) async {
        path = request.uri.path;
        body =
            jsonDecode(await utf8.decoder.bind(request).join())
                as Map<String, dynamic>;
        request.response
          ..statusCode = 200
          ..headers.contentType = ContentType.json
          ..write(jsonEncode({'message': 'Your account was deleted.'}));
        await request.response.close();
      });
      addTearDown(() => server.close(force: true));
      final state = _owner('http://127.0.0.1:${server.port}');

      await state.deleteAccount('secret-password');

      expect(path, '/auth/me/delete');
      expect(body, {'currentPassword': 'secret-password'});
      expect(state.signedIn, isFalse);
      expect(state.shops, isEmpty);
    });

    test('keeps the session when the password is wrong', () async {
      final server = await _server((request) async {
        request.response
          ..statusCode = 400
          ..headers.contentType = ContentType.json
          ..write(jsonEncode({'message': 'Your current password is wrong'}));
        await request.response.close();
      });
      addTearDown(() => server.close(force: true));
      final state = _owner('http://127.0.0.1:${server.port}');

      await expectLater(
        state.deleteAccount('wrong'),
        throwsA(isA<ApiException>()),
      );
      expect(state.signedIn, isTrue);
    });
  });
}
