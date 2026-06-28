import 'dart:convert';

import 'package:http/http.dart' as http;

import '../model/model_cuaca_kolam.dart';

class LayananCuacaKolam {
  Future<ModelCuacaKolam> ambilCuaca({
    double latitude = -6.2,
    double longitude = 106.816666,
  }) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'current': 'temperature_2m,rain,weather_code,wind_speed_10m',
      'timezone': 'Asia/Jakarta',
    });

    final response = await http.get(uri).timeout(const Duration(seconds: 20));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Gagal mengambil data cuaca (${response.statusCode})');
    }

    return ModelCuacaKolam.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
  }
}
