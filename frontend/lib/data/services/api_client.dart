import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../core/config/api_config.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Thin wrapper over `http` that adds the base URL, JSON encoding, the admin
/// token and readable error messages (FastAPI `detail`).
class ApiClient {
  ApiClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  final http.Client _http;
  static const _timeout = Duration(seconds: 30);

  /// Set by AuthProvider after login; sent as `Authorization: Bearer <token>`.
  String? token;

  /// Called when the server answers 401 to an authenticated request.
  void Function()? onUnauthorized;

  Uri _uri(String path, [Map<String, String?>? query]) {
    final params = <String, String>{};
    query?.forEach((k, v) {
      if (v != null && v.isNotEmpty) params[k] = v;
    });
    final uri = Uri.parse('${ApiConfig.baseUrl}$path');
    return params.isEmpty ? uri : uri.replace(queryParameters: params);
  }

  Map<String, String> _headers({bool json = true}) => {
        'Accept': 'application/json',
        if (json) 'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<dynamic> get(String path, {Map<String, String?>? query}) =>
      _send(() => _http.get(_uri(path, query), headers: _headers(json: false)));

  Future<dynamic> post(String path, [Object? body]) =>
      _send(() => _http.post(_uri(path), headers: _headers(), body: jsonEncode(body ?? {})));

  Future<dynamic> put(String path, Object body) =>
      _send(() => _http.put(_uri(path), headers: _headers(), body: jsonEncode(body)));

  Future<dynamic> patch(String path, Object body) =>
      _send(() => _http.patch(_uri(path), headers: _headers(), body: jsonEncode(body)));

  Future<dynamic> delete(String path) =>
      _send(() => _http.delete(_uri(path), headers: _headers(json: false)));

  /// Multipart upload of an image (works on web and mobile since it uses bytes).
  Future<dynamic> uploadImage(String path, {required List<int> bytes, required String filename}) {
    return _send(() async {
      final request = http.MultipartRequest('POST', _uri(path))
        ..headers.addAll(_headers(json: false))
        ..files.add(http.MultipartFile.fromBytes(
          'file',
          bytes,
          filename: filename,
          contentType: _imageType(filename),
        ));
      final streamed = await _http.send(request);
      return http.Response.fromStream(streamed);
    }, timeout: const Duration(seconds: 90));
  }

  Future<dynamic> _send(Future<http.Response> Function() call, {Duration timeout = _timeout}) async {
    final http.Response response;
    try {
      response = await call().timeout(timeout);
    } on TimeoutException {
      throw ApiException('The server took too long to respond. Please try again.');
    } catch (_) {
      throw ApiException(
        'Could not reach the server at ${ApiConfig.baseUrl}. Check that the backend is running.',
      );
    }
    return _decode(response);
  }

  dynamic _decode(http.Response response) {
    dynamic body;
    if (response.bodyBytes.isNotEmpty) {
      try {
        body = jsonDecode(utf8.decode(response.bodyBytes));
      } catch (_) {
        body = null;
      }
    }
    final code = response.statusCode;
    if (code >= 200 && code < 300) return body;

    if (code == 401 && token != null) onUnauthorized?.call();
    throw ApiException(_message(body) ?? 'Something went wrong (error $code).', statusCode: code);
  }

  /// FastAPI errors look like {"detail": "text"} or {"detail": [{"loc": [...], "msg": "..."}]}.
  static String? _message(dynamic body) {
    if (body is! Map) return null;
    final detail = body['detail'];
    if (detail is String) return detail;
    if (detail is List && detail.isNotEmpty && detail.first is Map) {
      final first = detail.first as Map;
      final msg = (first['msg'] ?? '').toString().replaceFirst('Value error, ', '');
      final loc = first['loc'];
      if (loc is List && loc.length > 1) {
        final field = loc.last.toString().replaceAll('_', ' ');
        return '$field: $msg';
      }
      return msg;
    }
    return null;
  }

  static MediaType _imageType(String filename) {
    final name = filename.toLowerCase();
    if (name.endsWith('.png')) return MediaType('image', 'png');
    if (name.endsWith('.webp')) return MediaType('image', 'webp');
    return MediaType('image', 'jpeg');
  }
}
