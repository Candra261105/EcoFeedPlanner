import '../model/model_kolam.dart';
import '../model/model_log_pertumbuhan.dart';
import '../model/model_pengguna_aplikasi.dart';
import '../model/model_simulasi_pakan.dart';
import 'layanan_kalkulator_pakan.dart';
import 'penyimpanan_data_lokal.dart';

class LayananDataDemo {
  Future<void> seed(ModelPenggunaAplikasi user) async {
    final pondKey = LocalDataStore.instance.userScope(user.id.toString(), 'ponds');
    final growthKey = LocalDataStore.instance.userScope(user.id.toString(), 'growth_logs');
    final simulationKey = LocalDataStore.instance.userScope(user.id.toString(), 'simulations');

    final pondRecords = await LocalDataStore.instance.readJsonList(pondKey);
    final pond = pondRecords.isEmpty
        ? ModelKolam(
            id: DateTime.now().millisecondsSinceEpoch,
            userId: user.id,
            pondName: 'Kolam Demo Lele',
            fishType: 'Lele',
            fishCount: 1000,
            fishAge: 35,
            averageWeight: 80,
            targetHarvestDay: 90,
            estimatedPricePerKg: 0,
            note: 'Data contoh untuk melihat alur aplikasi.',
            targetHarvestWeightGram: 180,
            createdAt: DateTime.now(),
          )
        : ModelKolam.fromJson(pondRecords.first);

    if (pondRecords.isEmpty) {
      pondRecords.add(pond.toJson());
      await LocalDataStore.instance.writeJsonList(pondKey, pondRecords);
    }

    final growthRecords = await LocalDataStore.instance.readJsonList(growthKey);
    final hasDemoLogs = growthRecords.any((item) => (item['pond_id'] as num?)?.toInt() == pond.id);
    if (!hasDemoLogs) {
      final firstDate = DateTime.now().subtract(const Duration(days: 7));
      final firstBiomass = FeedCalculatorService.calculateBiomass(980, 60);
      final secondBiomass = FeedCalculatorService.calculateBiomass(970, 80);
      final growthIncreaseKg = secondBiomass - firstBiomass;
      final totalFeed = 20.0;

      growthRecords.addAll([
        ModelLogPertumbuhan(
          id: DateTime.now().millisecondsSinceEpoch,
          userId: user.id,
          pondId: pond.id,
          pondName: pond.pondName,
          formulaId: 0,
          formulaName: 'Manual',
          date: firstDate,
          averageWeight: 60,
          aliveFishCount: 980,
          deadFishCount: 20,
          totalFeedUsed: 18,
          biomass: firstBiomass,
          note: 'Log awal demo',
        ).toJson(),
        ModelLogPertumbuhan(
          id: DateTime.now().millisecondsSinceEpoch + 1,
          userId: user.id,
          pondId: pond.id,
          pondName: pond.pondName,
          formulaId: 0,
          formulaName: 'Manual',
          date: DateTime.now(),
          averageWeight: 80,
          aliveFishCount: 970,
          deadFishCount: 10,
          totalFeedUsed: totalFeed,
          biomass: secondBiomass,
          fcr: growthIncreaseKg > 0 ? totalFeed / growthIncreaseKg : null,
          previousAverageWeight: 60,
          growthIncreaseKg: growthIncreaseKg,
          note: 'Log kedua demo',
        ).toJson(),
      ]);
      await LocalDataStore.instance.writeJsonList(growthKey, growthRecords);
    }

    final simulationRecords = await LocalDataStore.instance.readJsonList(simulationKey);
    final hasDemoSimulation = simulationRecords.any((item) => (item['pond_id'] as num?)?.toInt() == pond.id);
    if (!hasDemoSimulation) {
      final dailyFeedKg = pond.calculateDailyFeed(3);
      final materials = [
        ModelBahanSimulasi(
          materialId: 1,
          materialName: 'Dedak',
          percentage: 40,
          pricePerKg: 3500,
          costPerDay: dailyFeedKg * 0.4 * 3500,
        ),
        ModelBahanSimulasi(
          materialId: 2,
          materialName: 'Ampas Tahu',
          percentage: 35,
          pricePerKg: 2500,
          costPerDay: dailyFeedKg * 0.35 * 2500,
        ),
        ModelBahanSimulasi(
          materialId: 5,
          materialName: 'Azolla',
          percentage: 25,
          pricePerKg: 1500,
          costPerDay: dailyFeedKg * 0.25 * 1500,
        ),
      ];
      final mixPrice = FeedCalculatorService.calculateMixedPricePerKg(materials);
      final factoryCost = dailyFeedKg * 12000;
      final mixCost = dailyFeedKg * mixPrice;
      final saving = factoryCost - mixCost;

      simulationRecords.add(
        ModelSimulasiPakan(
          id: DateTime.now().millisecondsSinceEpoch,
          userId: user.id,
          pondId: pond.id,
          pondName: pond.pondName,
          formulaId: 0,
          formulaName: 'Campuran Demo',
          biomassKg: pond.biomass,
          feedPercentage: 3,
          dailyFeedKg: dailyFeedKg,
          factoryFeedPrice: 12000,
          alternativeFeedPrice: mixPrice,
          factoryCost: factoryCost,
          mixCost: mixCost,
          dailySaving: saving,
          monthlySaving: saving * 30,
          savingPercent: FeedCalculatorService.calculateSavingPercent(factoryCost, mixCost),
          materials: materials,
          note: 'Simulasi demo otomatis',
          createdAt: DateTime.now(),
        ).toJson(),
      );
      await LocalDataStore.instance.writeJsonList(simulationKey, simulationRecords);
    }
  }
}

typedef DemoDataService = LayananDataDemo;
