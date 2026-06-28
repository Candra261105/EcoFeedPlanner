class ModelKolam {
  final int id;
  final int userId;
  final String pondName;
  final String fishType;
  final int fishCount;
  final int fishAge;
  final double averageWeight;
  final int targetHarvestDay;
  final double estimatedPricePerKg;
  final String note;
  final double targetHarvestWeightGram;
  final DateTime createdAt;
  final DateTime updatedAt;

  ModelKolam({
    required this.id,
    required this.userId,
    required this.pondName,
    required this.fishType,
    required this.fishCount,
    required this.fishAge,
    required this.averageWeight,
    required this.targetHarvestDay,
    required this.estimatedPricePerKg,
    this.note = '',
    this.targetHarvestWeightGram = 0,
    required this.createdAt,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? createdAt;

  ModelKolam copyWith({
    int? id,
    int? userId,
    String? pondName,
    String? fishType,
    int? fishCount,
    int? fishAge,
    double? averageWeight,
    int? targetHarvestDay,
    double? estimatedPricePerKg,
    String? note,
    double? targetHarvestWeightGram,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ModelKolam(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      pondName: pondName ?? this.pondName,
      fishType: fishType ?? this.fishType,
      fishCount: fishCount ?? this.fishCount,
      fishAge: fishAge ?? this.fishAge,
      averageWeight: averageWeight ?? this.averageWeight,
      targetHarvestDay: targetHarvestDay ?? this.targetHarvestDay,
      estimatedPricePerKg: estimatedPricePerKg ?? this.estimatedPricePerKg,
      note: note ?? this.note,
      targetHarvestWeightGram:
          targetHarvestWeightGram ?? this.targetHarvestWeightGram,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get name => pondName;
  int get ageDays => fishAge;
  double get averageWeightGram => averageWeight;
  String get notes => note;
  double get biomassKg => biomass;

  factory ModelKolam.fromJson(Map<String, dynamic> json) {
    final createdAt = json['created_at'] != null
        ? DateTime.parse(json['created_at'].toString())
        : DateTime.now();

    return ModelKolam(
      id: _int(json['id']),
      userId: _int(json['user_id']),
      pondName: _string(json['pond_name'], _string(json['name'])),
      fishType: _string(json['fish_type'], _string(json['species'])),
      fishCount: _int(json['fish_count'], _int(json['quantity'])),
      fishAge: _int(json['fish_age'], _int(json['age_days'])),
      averageWeight: _double(
        json['average_weight'],
        _double(json['average_weight_gram']),
      ),
      targetHarvestDay: _int(json['target_harvest_day']),
      estimatedPricePerKg: _double(json['estimated_price_per_kg']),
      note: _string(json['note']),
      targetHarvestWeightGram: _double(json['target_harvest_weight_gram']),
      createdAt: createdAt,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'].toString())
          : createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id > 0) 'id': id,
      'user_id': userId,
      'name': pondName,
      'pond_name': pondName,
      'species': fishType,
      'fish_type': fishType,
      'quantity': fishCount,
      'fish_count': fishCount,
      'age_days': fishAge,
      'fish_age': fishAge,
      'average_weight_gram': averageWeight,
      'average_weight': averageWeight,
      'target_harvest_weight_gram': targetHarvestWeightGram,
      'target_harvest_day': targetHarvestDay,
      'estimated_price_per_kg': estimatedPricePerKg,
      'note': note,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  double get biomass => (fishCount * averageWeight) / 1000;

  double calculateDailyFeed(double percentage) => biomass * (percentage / 100);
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
