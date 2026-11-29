import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../errors/api_exception.dart';
import '../storage/token_storage.dart';
import 'progress_multipart_request.dart';

class ApiClient {
  ApiClient(this.tokenStorage);

  final TokenStorage tokenStorage;

  Uri _url(String path) {
    final base = ApiConfig.baseUrl.endsWith('/')
        ? ApiConfig.baseUrl.substring(0, ApiConfig.baseUrl.length - 1)
        : ApiConfig.baseUrl;

    return Uri.parse('$base/$path');
  }

  Future<Map<String, String>> _headers() async {
    final token = await tokenStorage.getToken();

    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>> get(String path) async {
    final response = await http
        .get(_url(path), headers: await _headers())
        .timeout(const Duration(seconds: 20));

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await http
        .post(_url(path), headers: await _headers(), body: jsonEncode(body))
        .timeout(const Duration(seconds: 25));

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> put(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await http
        .put(_url(path), headers: await _headers(), body: jsonEncode(body))
        .timeout(const Duration(seconds: 25));

    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required Map<String, String> fields,
    required List<MapEntry<String, String>> files,
    void Function(int sent, int total)? onProgress,
  }) async {
    final request = ProgressMultipartRequest(
      'POST',
      _url(path),
      onProgress: onProgress,
    );
    final token = await tokenStorage.getToken();
    request.headers['Accept'] = 'application/json';
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.fields.addAll(fields);
    for (final file in files) {
      request.files.add(
        await http.MultipartFile.fromPath(file.key, file.value),
      );
    }
    final streamed = await request.send().timeout(const Duration(seconds: 60));
    final response = await http.Response.fromStream(streamed);
    return _handleResponse(response);
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    Map<String, dynamic> result = {};

    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        result = decoded;
      }
    } catch (_) {
      // Respons server bukan JSON.
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return result;
    }

    String message =
        result['message']?.toString() ?? 'Terjadi kesalahan pada server.';

    final errors = result['errors'];

    if (errors is Map && errors.isNotEmpty) {
      final firstError = errors.values.first;

      if (firstError is List && firstError.isNotEmpty) {
        message = firstError.first.toString();
      }
    }

    throw ApiException(
      message: message,
      statusCode: response.statusCode,
      code: result['code']?.toString(),
    );
  }
}
