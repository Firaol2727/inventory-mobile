import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:koo/core/api_client.dart';

void main() {
  test(
    'uploadFile sends a well-formed multipart body with the token',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final captured = <String, Object?>{};
      server.listen((request) async {
        final bytes = await request.fold<List<int>>(
          [],
          (all, chunk) => all..addAll(chunk),
        );
        captured['path'] = request.uri.path;
        captured['method'] = request.method;
        captured['type'] = request.headers.value(HttpHeaders.contentTypeHeader);
        captured['auth'] = request.headers.value(
          HttpHeaders.authorizationHeader,
        );
        captured['length'] = request.headers.contentLength;
        captured['body'] = bytes;
        request.response
          ..statusCode = 201
          ..headers.contentType = ContentType.json
          ..write(jsonEncode({'imageFile': 'abc.webp'}));
        await request.response.close();
      });

      final dir = await Directory.systemTemp.createTemp('koo-upload-');
      final file = File('${dir.path}/photo.jpg');
      final payload = List<int>.generate(
        300,
        (i) => i % 256,
      ); // binary, incl. CR/LF bytes
      await file.writeAsBytes(payload);

      final api = ApiClient(baseUrl: 'http://127.0.0.1:${server.port}/api/v1/')
        ..token = 'test-token';
      final result = await api.uploadFile(
        '/products/p1/image',
        field: 'image',
        file: file,
      );

      expect(result, {'imageFile': 'abc.webp'});
      expect(captured['method'], 'POST');
      expect(captured['path'], '/api/v1/products/p1/image');
      expect(captured['auth'], 'Bearer test-token');
      final type = captured['type'] as String;
      expect(type, startsWith('multipart/form-data; boundary='));
      final boundary = type.split('boundary=').last;

      final body = captured['body'] as List<int>;
      expect(captured['length'], body.length);
      final head = utf8.encode(
        '--$boundary\r\n'
        'Content-Disposition: form-data; name="image"; filename="photo.jpg"\r\n'
        'Content-Type: image/jpeg\r\n\r\n',
      );
      final tail = utf8.encode('\r\n--$boundary--\r\n');
      expect(body.sublist(0, head.length), head);
      expect(body.sublist(head.length, body.length - tail.length), payload);
      expect(body.sublist(body.length - tail.length), tail);

      await server.close(force: true);
      await dir.delete(recursive: true);
    },
  );

  test('productImageUrl uses the file name as a cache key', () {
    final api = ApiClient(baseUrl: 'http://host/api/v1');
    expect(
      api.productImageUrl('p1', 'f.webp'),
      'http://host/api/v1/products/p1/image?v=f.webp',
    );
  });
}
