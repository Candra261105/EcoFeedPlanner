class ModelPenggunaAplikasi {
  final int id;
  final String name;
  final String email;
  final String? pathFotoProfil;
  final DateTime createdAt;

  const ModelPenggunaAplikasi({
    required this.id,
    required this.name,
    required this.email,
    this.pathFotoProfil,
    required this.createdAt,
  });

  ModelPenggunaAplikasi copyWith({
    int? id,
    String? name,
    String? email,
    String? pathFotoProfil,
    DateTime? createdAt,
  }) {
    return ModelPenggunaAplikasi(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      pathFotoProfil: pathFotoProfil ?? this.pathFotoProfil,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory ModelPenggunaAplikasi.fromJson(Map<String, dynamic> json) {
    return ModelPenggunaAplikasi(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      pathFotoProfil: json['path_foto_profil']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'].toString())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'path_foto_profil': pathFotoProfil,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
