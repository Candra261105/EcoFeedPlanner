import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class PenyimpananDataLokal {
  PenyimpananDataLokal._();

  static final PenyimpananDataLokal instance = PenyimpananDataLokal._();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  SharedPreferences get _storage {
    final prefs = _prefs;
    if (prefs == null) {
      throw StateError('PenyimpananDataLokal belum diinisialisasi');
    }
    return prefs;
  }

  Future<List<Map<String, dynamic>>> readJsonList(String key) async {
    await init();
    final raw = _storage.getString(key);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];

    return decoded
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  Future<void> writeJsonList(
    String key,
    List<Map<String, dynamic>> value,
  ) async {
    await init();
    await _storage.setString(key, jsonEncode(value));
  }

  Future<Map<String, dynamic>?> readJsonMap(String key) async {
    await init();
    final raw = _storage.getString(key);
    if (raw == null || raw.isEmpty) return null;

    final decoded = jsonDecode(raw);
    if (decoded is! Map) return null;

    return Map<String, dynamic>.from(decoded);
  }

  Future<void> writeJsonMap(String key, Map<String, dynamic> value) async {
    await init();
    await _storage.setString(key, jsonEncode(value));
  }

  Future<void> remove(String key) async {
    await init();
    await _storage.remove(key);
  }

  String userScope(String userId, String suffix) => 'ecofeed_${suffix}_$userId';
}

typedef LocalDataStore = PenyimpananDataLokal;
