import '../model/model_kolam.dart';
import '../model/model_log_pertumbuhan.dart';
import '../model/model_simulasi_pakan.dart';

class LayananKalkulatorPakan {
  static double calculateBiomass(int fishCount, double averageWeightGrams) {
    return (fishCount * averageWeightGrams) / 1000;
  }

  static double calculateDailyFeedKg(double biomassKg, double feedPercentage) {
    return biomassKg * (feedPercentage / 100);
  }

  static double calculateDailyFeed(ModelKolam pond, double feedPercentage) {
    return calculateDailyFeedKg(pond.biomass, feedPercentage);
  }

  static double calculateFactoryCost(double dailyFeedKg, double pricePerKg) {
    return dailyFeedKg * pricePerKg;
  }

  static double calculateMixedPricePerKg(
    List<ModelBahanSimulasi> materials,
  ) {
    if (materials.isEmpty) return 0;
    return materials.fold<double>(
      0,
      (total, item) => total + (item.pricePerKg * item.percentage / 100),
    );
  }

  static double calculateMixedDailyCost(
    double dailyFeedKg,
    List<ModelBahanSimulasi> materials,
  ) {
    return dailyFeedKg * calculateMixedPricePerKg(materials);
  }

  static double calculateSaving(double factoryCost, double mixCost) {
    return factoryCost - mixCost;
  }

  static double calculateSavingPercent(double factoryCost, double mixCost) {
    if (factoryCost <= 0) return 0;
    return ((factoryCost - mixCost) / factoryCost) * 100;
  }

  static double? calculateFCR(
    double currentBiomass,
    double previousBiomass,
    double totalFeedUsed,
  ) {
    return ModelLogPertumbuhan.calculateFCR(
      currentBiomass,
      previousBiomass,
      totalFeedUsed,
    );
  }

  static String getFCRInterpretation(double? fcr) {
    if (fcr == null) return 'Belum tersedia';
    if (fcr < 1.2) return 'Sangat Efisien';
    if (fcr < 1.5) return 'Cukup Efisien';
    if (fcr < 2.0) return 'Boros';
    return 'Perlu Evaluasi';
  }

  static Map<String, double> calculateCostComparison({
    required double dailyFeedKg,
    required double factoryPricePerKg,
    required double alternativePricePerKg,
    int days = 30,
  }) {
    final dailyFactory = dailyFeedKg * factoryPricePerKg;
    final dailyAlternative = dailyFeedKg * alternativePricePerKg;
    final dailySaving = dailyFactory - dailyAlternative;

    return {
      'dailyFactoryCost': dailyFactory,
      'dailyAlternativeCost': dailyAlternative,
      'dailySaving': dailySaving,
      'periodFactoryCost': dailyFactory * days,
      'periodAlternativeCost': dailyAlternative * days,
      'periodSaving': dailySaving * days,
    };
  }

  static double calculateEstimatedHarvestValue(
    int fishCount,
    double averageWeightGrams,
    double pricePerKg,
  ) {
    final totalWeightKg = calculateBiomass(fishCount, averageWeightGrams);
    return totalWeightKg * pricePerKg;
  }

  static double calculateEstimatedProfit({
    required int fishCount,
    required double averageWeightGrams,
    required double pricePerKg,
    required double totalFeedCost,
    double otherCosts = 0,
  }) {
    final harvestValue = calculateEstimatedHarvestValue(
      fishCount,
      averageWeightGrams,
      pricePerKg,
    );
    return harvestValue - totalFeedCost - otherCosts;
  }

  static Map<String, dynamic> getRecommendation({
    required double? fcr,
    required double dailySaving,
    required List<ModelLogPertumbuhan> logs,
  }) {
    if (logs.length < 2) {
      return {
        'status': 'insufficient_data',
        'message': 'Butuh minimal 2 log pertumbuhan untuk evaluasi',
        'action': 'Tambahkan log pertumbuhan mingguan',
      };
    }

    final lastWeight = logs.last.averageWeight;
    final previousWeight = logs[logs.length - 2].averageWeight;
    final growthDecreasing = lastWeight < previousWeight;

    if (dailySaving > 0) {
      if (fcr != null && fcr < 1.2 && !growthDecreasing) {
        return {
          'status': 'excellent',
          'message': 'Formula sangat baik. Hemat biaya dan efisiensi tinggi.',
          'action': 'Lanjutkan formula saat ini',
        };
      }

      if (fcr != null && fcr < 1.5 && !growthDecreasing) {
        return {
          'status': 'good',
          'message': 'Formula cukup baik dan masih efisien.',
          'action': 'Pantau pertumbuhan ikan secara rutin',
        };
      }

      if (growthDecreasing) {
        return {
          'status': 'warning',
          'message': 'Biaya hemat tetapi pertumbuhan turun.',
          'action': 'Evaluasi komposisi bahan dan protein',
        };
      }

      return {
        'status': 'needs_evaluation',
        'message': 'Formula perlu evaluasi lebih lanjut.',
        'action': 'Periksa kualitas bahan alternatif',
      };
    }

    return {
      'status': 'expensive',
      'message': 'Pakan alternatif lebih mahal dari pakan pabrik.',
      'action': 'Cari komposisi bahan yang lebih murah',
    };
  }

  static double calculateSurvivalRate(int initialCount, int currentCount) {
    if (initialCount == 0) return 0;
    return (currentCount / initialCount) * 100;
  }

  static double? calculateADG(
    double currentWeight,
    double previousWeight,
    int daysBetween,
  ) {
    if (daysBetween <= 0) return null;
    return (currentWeight - previousWeight) / daysBetween;
  }
}

typedef FeedCalculatorService = LayananKalkulatorPakan;
