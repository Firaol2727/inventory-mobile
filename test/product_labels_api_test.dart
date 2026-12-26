import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';
import 'package:koo/core/app_state.dart';
import 'package:koo/core/token_store.dart';

// Plain test with a real local HTTP server. Kept apart from widget tests, whose test binding
// replaces HttpClient with one that always answers 400 (see account_export_api_test.dart).

void main() {
  test('asks the server for labels of the given products as a PDF', () async {
    String? method;
    String? path;
    Map<String, dynamic>? sent;
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      method = request.method;
      path = request.uri.path;
      sent =
          jsonDecode(await utf8.decoder.bind(request).join())
              as Map<String, dynamic>;
      request.response
        ..statusCode = 200
        ..headers.contentType = ContentType('application', 'pdf')
        ..add([0x25, 0x50, 0x44, 0x46]);
      await request.response.close();
    });
    final state = AppState(
      ApiClient(baseUrl: 'http://127.0.0.1:${server.port}/api/v1')
        ..token = 't',
      TokenStore(),
    );

    final bytes = await state.downloadProductLabels(['p-1', 'p-2']);

    expect(method, 'POST');
    expect(path, endsWith('/products/labels'));
    expect(sent, {
      'ids': ['p-1', 'p-2'],
    });
    expect(bytes, [0x25, 0x50, 0x44, 0x46]);

    await state.downloadProductLabels(['p-1'], includePrice: false);
    expect(sent, {
      'ids': ['p-1'],
      'includePrice': false,
    });
  });
}
