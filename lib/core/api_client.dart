import 'dart:async';
import 'dart:convert';
import 'dart:io';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;
  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({String? baseUrl})
    : baseUrl =
          (baseUrl ??
                  const String.fromEnvironment(
                    'API_BASE_URL',
                    defaultValue: 'http://10.0.2.2:3000/api/v1',
                  ))
              .replaceFirst(RegExp(r'/$'), '');

  final String baseUrl;
  final HttpClient _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 12);
  String? token;

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);
  Future<dynamic> post(String path, [Object? body]) =>
      _send('POST', path, body: body);
  Future<dynamic> patch(String path, [Object? body]) =>
      _send('PATCH', path, body: body);
  Future<dynamic> delete(String path) => _send('DELETE', path);

  /// Uploads one file as multipart/form-data (field [field]).
  Future<dynamic> uploadFile(
    String path, {
    required String field,
    required File file,
  }) async {
    final boundary = 'koo-${DateTime.now().microsecondsSinceEpoch}';
    final name = file.uri.pathSegments.last.replaceAll('"', '');
    const crlf = '\r\n';
    final head = utf8.encode(
      '--$boundary$crlf'
      'Content-Disposition: form-data; name="$field"; filename="$name"$crlf'
      'Content-Type: ${_imageType(name)}$crlf$crlf',
    );
    final tail = utf8.encode('$crlf--$boundary--$crlf');
    return _send(
      'POST',
      path,
      rawBody: [...head, ...await file.readAsBytes(), ...tail],
      rawContentType: 'multipart/form-data; boundary=$boundary',
    );
  }

  /// Authorization header for requests made outside [_send], e.g. Image.network.
  Map<String, String> get authHeaders => {
    if (token != null) HttpHeaders.authorizationHeader: 'Bearer $token',
  };

  /// URL of a product photo. The file name changes when the photo is replaced,
  /// so it doubles as a cache key.
  String productImageUrl(Object productId, Object imageFile) =>
      '$baseUrl/products/$productId/image?v=$imageFile';

  static String _imageType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();
    return switch (extension) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      'heic' => 'image/heic',
      'heif' => 'image/heif',
      _ => 'image/jpeg',
    };
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, String>? query,
    List<int>? rawBody,
    String? rawContentType,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    try {
      final request = await _client
          .openUrl(method, uri)
          .timeout(const Duration(seconds: 15));
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      if (token != null) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      if (rawBody != null) {
        request.headers.set(HttpHeaders.contentTypeHeader, rawContentType!);
        request.contentLength = rawBody.length;
        request.add(rawBody);
      } else if (body != null) {
        request.headers.contentType = ContentType.json;
        request.write(jsonEncode(body));
      }
      final response = await request.close().timeout(
        const Duration(seconds: 25),
      );
      final text = await utf8.decoder.bind(response).join();
      dynamic data;
      if (text.isNotEmpty) {
        try {
          data = jsonDecode(text);
        } catch (_) {
          data = text;
        }
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        if (response.statusCode == 401) token = null;
        final message = data is Map ? data['message'] : null;
        throw ApiException(
          message is List
              ? message.join('\n')
              : (message?.toString() ??
                    'Request failed (${response.statusCode})'),
          statusCode: response.statusCode,
        );
      }
      return data;
    } on ApiException {
      rethrow;
    } on SocketException catch (error) {
      throw ApiException(
        'Could not reach the server. Check the API address and your connection. (${error.message})',
      );
    } on TimeoutException {
      throw const ApiException('The request timed out. Please try again.');
    } on FormatException {
      throw const ApiException('The server returned an invalid response.');
    }
  }

  void close() => _client.close(force: true);
}
