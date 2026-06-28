import 'dart:convert';

import 'package:http/http.dart' as http;

import '../konfigurasi/konfigurasi_api.dart';
import '../model/model_bahan_pakan.dart';

class LayananApiBahan {
  static final List<ModelBahanPakan> _fallbackMaterials = [
    ModelBahanPakan(
      id: 1,
      name: 'Dedak',
      category: 'Energi',
      pricePerKg: 3500,
      protein: 12,
      note: 'Murah, cocok sebagai sumber energi dasar',
      source: 'dummy',
    ),
    ModelBahanPakan(
      id: 2,
      name: 'Ampas Tahu',
      category: 'Protein',
      pricePerKg: 2500,
      protein: 18,
      note: 'Protein sedang, perlu penanganan segar',
      source: 'dummy',
    ),
    ModelBahanPakan(
      id: 3,
      name: 'Jagung Giling',
      category: 'Energi',
      pricePerKg: 5000,
      protein: 9,
      note: 'Sumber karbohidrat untuk energi',
      source: 'dummy',
    ),
    ModelBahanPakan(
      id: 4,
      name: 'Daun Kelor',
      category: 'Protein',
      pricePerKg: 6000,
      protein: 24,
      note: 'Tinggi protein dan vitamin',
      source: 'dummy',
    ),
    ModelBahanPakan(
      id: 5,
      name: 'Azolla',
      category: 'Hijauan',
      pricePerKg: 1500,
      protein: 20,
      note: 'Alternatif hijauan dengan protein baik',
      source: 'dummy',
    ),
    ModelBahanPakan(
      id: 6,
      name: 'Bekatul',
      category: 'Energi',
      pricePerKg: 2800,
      protein: 11,
      note: 'Banyak tersedia di pasar lokal',
      source: 'dummy',
    ),
  ];

  Future<List<ModelBahanPakan>> fetchMaterials() async {
    try {
      final endpoint = KonfigurasiApi.materialsEndpoint;
      if (endpoint.isNotEmpty) {
        final response = await http.get(Uri.parse(endpoint)).timeout(KonfigurasiApi.timeout);
        if (response.statusCode >= 200 && response.statusCode < 300) {
          final decoded = jsonDecode(response.body);
          if (decoded is List) {
            return decoded
                .map((item) => ModelBahanPakan.fromJson(Map<String, dynamic>.from(item as Map)))
                .toList();
          }
          if (decoded is Map && decoded['data'] is List) {
            return (decoded['data'] as List)
                .map((item) => ModelBahanPakan.fromJson(Map<String, dynamic>.from(item as Map)))
                .toList();
          }
        }
      }
    } catch (_) {
      // Gunakan fallback lokal.
    }

    return List<ModelBahanPakan>.from(_fallbackMaterials);
  }
}

typedef MaterialApiService = LayananApiBahan;
