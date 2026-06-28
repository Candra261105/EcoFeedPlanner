import 'package:flutter/material.dart';

import '../layanan/layanan_api_bahan.dart';
import '../model/model_bahan_pakan.dart';

class PenyediaBahan with ChangeNotifier {
  final LayananApiBahan _service = LayananApiBahan();

  List<ModelBahanPakan> _materials = [];
  bool _isLoading = false;
  String? _error;
  String _query = '';

  List<ModelBahanPakan> get materials => _materials;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get query => _query;

  List<ModelBahanPakan> get filteredMaterials {
    if (_query.trim().isEmpty) return _materials;
    final keyword = _query.toLowerCase();
    return _materials.where((material) {
      return material.name.toLowerCase().contains(keyword) ||
          material.category.toLowerCase().contains(keyword);
    }).toList();
  }

  Future<void> loadMaterials() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _materials = await _service.fetchMaterials();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  ModelBahanPakan? byId(int id) {
    for (final material in _materials) {
      if (material.id == id) {
        return material;
      }
    }
    return null;
  }
}

typedef MaterialProvider = PenyediaBahan;
