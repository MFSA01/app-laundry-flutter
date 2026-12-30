import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final int statusCode;

  const ApiException(this.message, [this.statusCode = 0]);

  @override
  String toString() => message;
}

class ApiService {
  ApiService({http.Client? client, this.token, this.onUnauthorized})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String? token;
  final Future<void> Function()? onUnauthorized;

  void close() => _client.close();

  static const _timeout = Duration(seconds: 15);

  Future<dynamic> request(
    String method,
    String url, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) async {
    Uri uri;

    try {
      uri = Uri.parse(url);
      if (queryParameters != null && queryParameters.isNotEmpty) {
        uri = uri.replace(
          queryParameters: {...uri.queryParameters, ...queryParameters},
        );
      }
    } on FormatException {
      throw const ApiException('URL API tidak valid');
    }

    final request = http.Request(method, uri);
    if (token != null) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.headers.addAll(const {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    });

    if (body != null) {
      request.body = jsonEncode(body);
    }

    late final http.Response response;

    try {
      response = await (() async {
        final streamed = await _client.send(request);
        return http.Response.fromStream(streamed);
      })().timeout(_timeout);
    } on TimeoutException {
      throw const ApiException('Server terlalu lama merespons');
    } on http.ClientException {
      throw const ApiException('Periksa koneksi internet');
    }

    // Sesi berakhir juga jika proxy mengembalikan 401 tanpa JSON.
    if (response.statusCode == 401 && token != null) {
      await onUnauthorized?.call();
      throw const ApiException(
        'Sesi telah berakhir. Silakan masuk kembali.',
        401,
      );
    }
    late final dynamic decoded;

    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      if (response.statusCode == 404) {
        throw const ApiException('Layanan tidak ditemukan', 404);
      }

      if (response.statusCode == 500) {
        throw const ApiException('Server sedang mengalami gangguan', 500);
      }

      throw ApiException(
        'Data server tidak sesuai format',
        response.statusCode,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw ApiException('Format response tidak valid', response.statusCode);
    }

    final statusBerhasil =
        response.statusCode >= 200 && response.statusCode < 300;

    if (!statusBerhasil || decoded['success'] != true) {
      var message = (decoded['message'] ?? '').toString().trim();

      if (message.isEmpty) {
        if (response.statusCode == 404) {
          message = 'Layanan tidak ditemukan';
        } else if (response.statusCode == 500) {
          message = 'Server sedang mengalami gangguan';
        } else {
          message = 'Request gagal (HTTP ${response.statusCode})';
        }
      }

      throw ApiException(message, response.statusCode);
    }

    return decoded['data'];
  }

  Future<List<dynamic>> getList(
    String url, {
    Map<String, String>? queryParameters,
  }) async {
    final data = await request('GET', url, queryParameters: queryParameters);

    if (data is! List) {
      throw const ApiException('Data API harus berbentuk List');
    }

    return data;
  }

  Future<dynamic> post(String url, Map<String, dynamic> body) {
    return request('POST', url, body: body);
  }

  Future<dynamic> put(
    String url,
    Map<String, dynamic> body, {
    Map<String, String>? queryParameters,
  }) {
    return request('PUT', url, body: body, queryParameters: queryParameters);
  }

  Future<dynamic> delete(String url, {Map<String, String>? queryParameters}) {
    return request('DELETE', url, queryParameters: queryParameters);
  }
}
