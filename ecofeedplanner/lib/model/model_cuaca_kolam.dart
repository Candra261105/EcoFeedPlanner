class ModelCuacaKolam {
  final double suhuCelsius;
  final double curahHujanMm;
  final double kecepatanAnginKmh;
  final int kodeCuaca;
  final DateTime waktu;

  const ModelCuacaKolam({
    required this.suhuCelsius,
    required this.curahHujanMm,
    required this.kecepatanAnginKmh,
    required this.kodeCuaca,
    required this.waktu,
  });

  factory ModelCuacaKolam.fromJson(Map<String, dynamic> json) {
    final current = Map<String, dynamic>.from(json['current'] as Map);
    return ModelCuacaKolam(
      suhuCelsius: (current['temperature_2m'] as num?)?.toDouble() ?? 0,
      curahHujanMm: (current['rain'] as num?)?.toDouble() ?? 0,
      kecepatanAnginKmh: (current['wind_speed_10m'] as num?)?.toDouble() ?? 0,
      kodeCuaca: (current['weather_code'] as num?)?.toInt() ?? 0,
      waktu: current['time'] != null ? DateTime.parse(current['time'].toString()) : DateTime.now(),
    );
  }

  String get kondisi {
    if (curahHujanMm > 8) return 'Hujan lebat';
    if (curahHujanMm > 0) return 'Hujan ringan';
    if (kodeCuaca >= 45 && kodeCuaca <= 48) return 'Berkabut';
    if (kodeCuaca >= 1 && kodeCuaca <= 3) return 'Berawan';
    return 'Cerah';
  }

  String get rekomendasiPakan {
    if (curahHujanMm > 8) {
      return 'Kurangi pakan 20-30% dan pantau kualitas air setelah hujan.';
    }
    if (suhuCelsius < 24) {
      return 'Suhu rendah. Beri pakan lebih sedikit dan pantau nafsu makan ikan.';
    }
    if (suhuCelsius > 33) {
      return 'Suhu tinggi. Beri pakan pagi/sore dan tingkatkan aerasi.';
    }
    return 'Kondisi cuaca normal. Jadwal pakan dapat berjalan seperti biasa.';
  }
}
