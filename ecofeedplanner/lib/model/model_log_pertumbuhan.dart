class ModelLogPertumbuhan {
  final int id;
  final int userId;
  final int pondId;
  final String pondName;
  final int formulaId;
  final String formulaName;
  final DateTime date;
  final double averageWeight;
  final int aliveFishCount;
  final int deadFishCount;
  final double totalFeedUsed;
  final double biomass;
  final double? fcr;
  final String note;
  final double previousAverageWeight;
  final double growthIncreaseKg;

  ModelLogPertumbuhan({
    required this.id,
    required this.userId,
    required this.pondId,
    required this.pondName,
    required this.formulaId,
    required this.formulaName,
    required this.date,
    required this.averageWeight,
    required this.aliveFishCount,
    this.deadFishCount = 0,
    required this.totalFeedUsed,
    required this.biomass,
    this.fcr,
    required this.note,
    this.previousAverageWeight = 0,
    this.growthIncreaseKg = 0,
  });

  ModelLogPertumbuhan copyWith({
    int? id,
    int? userId,
    int? pondId,
    String? pondName,
    int? formulaId,
    String? formulaName,
    DateTime? date,
    double? averageWeight,
    int? aliveFishCount,
    int? deadFishCount,
    double? totalFeedUsed,
    double? biomass,
    double? fcr,
    String? note,
    double? previousAverageWeight,
    double? growthIncreaseKg,
  }) {
    return ModelLogPertumbuhan(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      pondId: pondId ?? this.pondId,
      pondName: pondName ?? this.pondName,
      formulaId: formulaId ?? this.formulaId,
      formulaName: formulaName ?? this.formulaName,
      date: date ?? this.date,
      averageWeight: averageWeight ?? this.averageWeight,
      aliveFishCount: aliveFishCount ?? this.aliveFishCount,
      deadFishCount: deadFishCount ?? this.deadFishCount,
      totalFeedUsed: totalFeedUsed ?? this.totalFeedUsed,
      biomass: biomass ?? this.biomass,
      fcr: fcr ?? this.fcr,
      note: note ?? this.note,
      previousAverageWeight: previousAverageWeight ?? this.previousAverageWeight,
      growthIncreaseKg: growthIncreaseKg ?? this.growthIncreaseKg,
    );
  }

  double get averageWeightGram => averageWeight;
  double get biomassKg => biomass;
  double get totalFeedKg => totalFeedUsed;

  factory ModelLogPertumbuhan.fromJson(Map<String, dynamic> json) {
    return ModelLogPertumbuhan(
      id: _int(json['id']),
      userId: _int(json['user_id']),
      pondId: _int(json['pond_id']),
      pondName: _string(json['pond_name']),
      formulaId: _int(json['formula_id']),
      formulaName: _string(json['formula_name']),
      date: json['log_date'] != null
          ? DateTime.parse(json['log_date'].toString())
          : json['date'] != null
              ? DateTime.parse(json['date'].toString())
              : DateTime.now(),
      averageWeight: _double(
        json['average_weight_gram'],
        _double(json['average_weight']),
      ),
      aliveFishCount: _int(json['alive_fish_count']),
      deadFishCount: _int(json['dead_fish_count']),
      totalFeedUsed: _double(json['total_feed_kg'], _double(json['total_feed_used'])),
      biomass: _double(json['biomass_kg'], _double(json['biomass'])),
      fcr: json['fcr'] != null ? (json['fcr'] as num).toDouble() : null,
      note: _string(json['note']),
      previousAverageWeight: _double(json['previous_average_weight']),
      growthIncreaseKg: _double(json['growth_increase_kg']),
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
      'log_date': date.toIso8601String().split('T')[0],
      'date': date.toIso8601String(),
      'average_weight_gram': averageWeight,
      'average_weight': averageWeight,
      'alive_fish_count': aliveFishCount,
      'dead_fish_count': deadFishCount,
      'total_feed_kg': totalFeedUsed,
      'total_feed_used': totalFeedUsed,
      'biomass_kg': biomass,
      'biomass': biomass,
      'fcr': fcr,
      'note': note,
      'previous_average_weight': previousAverageWeight,
      'growth_increase_kg': growthIncreaseKg,
    };
  }

  static double? calculateFCR(
    double currentBiomass,
    double previousBiomass,
    double totalFeedUsed,
  ) {
    double biomassIncrease = currentBiomass - previousBiomass;
    if (biomassIncrease <= 0 || totalFeedUsed <= 0) return null;
    return totalFeedUsed / biomassIncrease;
  }

  String getFCRStatus() {
    if (fcr == null) return 'Belum tersedia';
    if (fcr! < 1.2) return 'Sangat Efisien';
    if (fcr! < 1.5) return 'Cukup Efisien';
    if (fcr! < 2.0) return 'Boros';
    return 'Perlu Evaluasi';
  }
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
