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

  Future<List<ModelBahanPakan>> fetchMaterials() async =>
      List<ModelBahanPakan>.from(_fallbackMaterials);
}

typedef MaterialApiService = LayananApiBahan;
