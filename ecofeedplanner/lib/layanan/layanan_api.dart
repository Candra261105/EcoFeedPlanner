import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class LayananApi {
  LayananApi({http.Client? client}) : _client = client ?? http.Client();

  static const baseUrl = String.fromEnvironment(
    'ALAMAT_API',
    defaultValue: 'http://127.0.0.1:8000/api',
  );
  static const _tokenKey = 'ecofeed_token';

  final http.Client _client;
  String? _token;
  bool _tokenLoaded = false;

  Future<String?> getToken() async {
    if (!_tokenLoaded) {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString(_tokenKey);
      _tokenLoaded = true;
    }
    return _token;
  }

  Future<void> saveToken(String token) async {
    _token = token;
    _tokenLoaded = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<void> deleteToken() async {
    _token = null;
    _tokenLoaded = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  Future<http.Response> _request(String method, String path,
      [Map<String, dynamic>? data]) async {
    final request = http.Request(method, Uri.parse('$baseUrl/$path'));
    final token = await getToken();
    request.headers.addAll({
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    });
    if (data != null) request.body = jsonEncode(data);
    return _client
        .send(request)
        .then(http.Response.fromStream)
        .timeout(const Duration(seconds: 20));
  }

  Future<http.Response> get(String path) => _request('GET', path);
  Future<http.Response> post(String path, Map<String, dynamic> data) =>
      _request('POST', path, data);
  Future<http.Response> put(String path, Map<String, dynamic> data) =>
      _request('PUT', path, data);
  Future<http.Response> delete(String path) => _request('DELETE', path);

  Future<Map<String, dynamic>> handleResponse(http.Response response) async {
    dynamic body;
    try {
      body = jsonDecode(response.body);
    } on FormatException {
      throw Exception('Respons server tidak valid. Coba lagi.');
    }
    if (response.statusCode >= 200 && response.statusCode < 300 && body is Map) {
      return Map<String, dynamic>.from(body);
    }
    if (response.statusCode == 401) await deleteToken();
    final message = body is Map ? body['message'] : null;
    throw Exception(response.statusCode >= 500
        ? 'Layanan sedang bermasalah. Coba lagi.'
        : message ?? 'Permintaan ditolak (${response.statusCode}).');
  }

  void close() => _client.close();
}

typedef ApiService = LayananApi;
