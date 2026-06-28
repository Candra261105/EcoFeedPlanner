class ModelBahanPakan {
  final int id;
  final String name;
  final String category;
  final double pricePerKg;
  final double protein;
  final String note;
  final String source;

  const ModelBahanPakan({
    required this.id,
    required this.name,
    required this.category,
    required this.pricePerKg,
    required this.protein,
    required this.note,
    required this.source,
  });

  factory ModelBahanPakan.fromJson(Map<String, dynamic> json) {
    return ModelBahanPakan(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      pricePerKg: (json['price_per_kg'] as num?)?.toDouble() ?? 0,
      protein: (json['protein'] as num?)?.toDouble() ?? 0,
      note: json['note']?.toString() ?? '',
      source: json['source']?.toString() ?? 'dummy',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price_per_kg': pricePerKg,
      'protein': protein,
      'note': note,
      'source': source,
    };
  }
}
