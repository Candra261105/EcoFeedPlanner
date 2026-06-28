import 'package:flutter/material.dart';

import '../layanan/layanan_cuaca_kolam.dart';
import '../model/model_cuaca_kolam.dart';

class PenyediaCuaca with ChangeNotifier {
  final LayananCuacaKolam _layanan = LayananCuacaKolam();

  ModelCuacaKolam? _cuaca;
  bool _sedangMemuat = false;
  String? _error;
  double _latitude = -6.2;
  double _longitude = 106.816666;

  ModelCuacaKolam? get cuaca => _cuaca;
  bool get sedangMemuat => _sedangMemuat;
  String? get error => _error;
  double get latitude => _latitude;
  double get longitude => _longitude;

  Future<void> muatCuaca({double? latitude, double? longitude}) async {
    try {
      _sedangMemuat = true;
      _error = null;
      if (latitude != null) _latitude = latitude;
      if (longitude != null) _longitude = longitude;
      notifyListeners();

      _cuaca = await _layanan.ambilCuaca(latitude: _latitude, longitude: _longitude);

      _sedangMemuat = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _sedangMemuat = false;
      notifyListeners();
    }
  }
}
