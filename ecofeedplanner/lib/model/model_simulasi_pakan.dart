class ModelBahanSimulasi {
  final int materialId;
  final String materialName;
  final double percentage;
  final double pricePerKg;
  final double costPerDay;

  const ModelBahanSimulasi({
    required this.materialId,
    required this.materialName,
    required this.percentage,
    required this.pricePerKg,
    required this.costPerDay,
  });

  factory ModelBahanSimulasi.fromJson(Map<String, dynamic> json) {
    return ModelBahanSimulasi(
      materialId: _int(json['material_id']),
      materialName: _string(json['material_name']),
      percentage: _double(json['percentage']),
      pricePerKg: _double(json['price_per_kg']),
      costPerDay: _double(json['cost_per_day']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'material_id': materialId,
      'material_name': materialName,
      'percentage': percentage,
      'price_per_kg': pricePerKg,
      'cost_per_day': costPerDay,
    };
  }
}

class ModelSimulasiPakan {
  final int id;
  final int userId;
  final int pondId;
  final String pondName;
  final int formulaId;
  final String formulaName;
  final double biomassKg;
  final double feedPercentage;
  final double dailyFeedKg;
  final double factoryFeedPrice;
  final double alternativeFeedPrice;
  final double factoryCost;
  final double mixCost;
  final double dailySaving;
  final double monthlySaving;
  final double savingPercent;
  final List<ModelBahanSimulasi> materials;
  final String note;
  final DateTime createdAt;

  ModelSimulasiPakan({
    required this.id,
    required this.userId,
    required this.pondId,
    required this.pondName,
    required this.formulaId,
    required this.formulaName,
    this.biomassKg = 0,
    this.feedPercentage = 0,
    required this.dailyFeedKg,
    required this.factoryFeedPrice,
    required this.alternativeFeedPrice,
    this.factoryCost = 0,
    this.mixCost = 0,
    required this.dailySaving,
    required this.monthlySaving,
    this.savingPercent = 0,
    this.materials = const [],
    this.note = '',
    required this.createdAt,
  });

  factory ModelSimulasiPakan.fromJson(Map<String, dynamic> json) {
    final items = <ModelBahanSimulasi>[];
    if (json['materials'] is List) {
      for (final item in json['materials'] as List) {
        items.add(
          ModelBahanSimulasi.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        );
      }
    }

    return ModelSimulasiPakan(
      id: _int(json['id']),
      userId: _int(json['user_id']),
      pondId: _int(json['pond_id']),
      pondName: _string(json['pond_name']),
      formulaId: _int(json['formula_id']),
      formulaName: _string(json['formula_name']),
      biomassKg: _double(json['biomass_kg']),
      feedPercentage: _double(json['feed_percentage']),
      dailyFeedKg: _double(json['daily_feed_kg']),
      factoryFeedPrice: _double(json['factory_feed_price']),
      alternativeFeedPrice: _double(json['alternative_feed_price']),
      factoryCost: _double(json['factory_cost']),
      mixCost: _double(json['mix_cost']),
      dailySaving: _double(json['daily_saving']),
      monthlySaving: _double(json['monthly_saving']),
      savingPercent: _double(json['saving_percent']),
      materials: items,
      note: _string(json['note']),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id > 0) 'id': id,
      'user_id': userId,
      'pond_id': pondId,
      'pond_name': pondName,
      'formula_id': formulaId,
      'formula_name': formulaName,
      'biomass_kg': biomassKg,
      'feed_percentage': feedPercentage,
      'daily_feed_kg': dailyFeedKg,
      'factory_feed_price': factoryFeedPrice,
      'alternative_feed_price': alternativeFeedPrice,
      'factory_cost': factoryCost,
      'mix_cost': mixCost,
      'daily_saving': dailySaving,
      'monthly_saving': monthlySaving,
      'saving_percent': savingPercent,
      'materials': materials.map((material) => material.toJson()).toList(),
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }

  double get dailyFactoryCost => dailyFeedKg * factoryFeedPrice;
  double get dailyAlternativeCost => dailyFeedKg * alternativeFeedPrice;
  double get monthlyFactoryCost => dailyFactoryCost * 30;
  double get monthlyAlternativeCost => dailyAlternativeCost * 30;
}

int _int(dynamic value, [int fallback = 0]) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

double _double(dynamic value, [double fallback = 0]) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

String _string(dynamic value, [String fallback = '']) {
  final text = value?.toString();
  return (text == null || text.isEmpty) ? fallback : text;
}
