import 'dart:convert';
import 'package:http/http.dart' as http;

import 'penyimpanan_data_lokal.dart';

class LayananApi {
  // Base URL - Ganti dengan URL Laravel Anda
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  // Untuk emulator Android, gunakan: http://10.0.2.2:8000/api
  // Untuk device fisik di jaringan yang sama: http://192.168.x.x:8000/api
  // Untuk Laragon dengan virtual host: http://ecofeed-api.test/api

  static const String _tokenKey = 'ecofeed_api_token';

  // Get token from secure storage
  Future<String?> getToken() async {
    final data = await PenyimpananDataLokal.instance.readJsonMap(_tokenKey);
    return data?['value']?.toString();
  }

  // Save token to secure storage
  Future<void> saveToken(String token) async {
    await PenyimpananDataLokal.instance.writeJsonMap(_tokenKey, {'value': token});
  }

  // Delete token from secure storage
  Future<void> deleteToken() async {
    await PenyimpananDataLokal.instance.remove(_tokenKey);
  }

  // GET request
  Future<http.Response> get(String endpoint) async {
    final token = await getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return response;
  }

  // POST request
  Future<http.Response> post(String endpoint, Map<String, dynamic> data) async {
    final token = await getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(data),
    );
    return response;
  }

  // PUT request
  Future<http.Response> put(String endpoint, Map<String, dynamic> data) async {
    final token = await getToken();
    final response = await http.put(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(data),
    );
    return response;
  }

  // DELETE request
  Future<http.Response> delete(String endpoint) async {
    final token = await getToken();
    final response = await http.delete(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
    return response;
  }

  // Handle API response
  Map<String, dynamic> handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception('API Error: ${response.statusCode} - ${response.body}');
    }
  }
}

typedef ApiService = LayananApi;
