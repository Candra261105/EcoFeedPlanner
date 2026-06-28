import 'package:flutter/material.dart';

import '../layanan/penyimpanan_data_lokal.dart';
import '../model/model_simulasi_pakan.dart';

class PenyediaSimulasi with ChangeNotifier {
  List<ModelSimulasiPakan> _simulations = [];
  bool _isLoading = false;
  String? _error;

  List<ModelSimulasiPakan> get simulations => _simulations;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadSimulations(int userId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final key = LocalDataStore.instance.userScope(userId.toString(), 'simulations');
      final records = await LocalDataStore.instance.readJsonList(key);
      _simulations = records.map(ModelSimulasiPakan.fromJson).toList();
      _simulations.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveSimulation(ModelSimulasiPakan simulation) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final key = LocalDataStore.instance.userScope(simulation.userId.toString(), 'simulations');
      final records = await LocalDataStore.instance.readJsonList(key);
      final nextId = records.isEmpty
          ? DateTime.now().millisecondsSinceEpoch
          : records
                  .map((item) => (item['id'] as num?)?.toInt() ?? 0)
                  .fold<int>(0, (maxId, id) => id > maxId ? id : maxId) +
              1;

      final saved = ModelSimulasiPakan(
        id: nextId,
        userId: simulation.userId,
        pondId: simulation.pondId,
        pondName: simulation.pondName,
        formulaId: simulation.formulaId,
        formulaName: simulation.formulaName,
        biomassKg: simulation.biomassKg,
        feedPercentage: simulation.feedPercentage,
        dailyFeedKg: simulation.dailyFeedKg,
        factoryFeedPrice: simulation.factoryFeedPrice,
        alternativeFeedPrice: simulation.alternativeFeedPrice,
        factoryCost: simulation.factoryCost,
        mixCost: simulation.mixCost,
        dailySaving: simulation.dailySaving,
        monthlySaving: simulation.monthlySaving,
        savingPercent: simulation.savingPercent,
        materials: simulation.materials,
        note: simulation.note,
        createdAt: simulation.createdAt,
      );

      records.add(saved.toJson());
      await LocalDataStore.instance.writeJsonList(key, records);
      await loadSimulations(simulation.userId);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> deleteSimulation(int userId, int simulationId) async {
    final key = LocalDataStore.instance.userScope(userId.toString(), 'simulations');
    final records = await LocalDataStore.instance.readJsonList(key);
    records.removeWhere((item) => (item['id'] as num?)?.toInt() == simulationId);
    await LocalDataStore.instance.writeJsonList(key, records);
    await loadSimulations(userId);
  }

  List<ModelSimulasiPakan> latestSimulations([int limit = 5]) {
    return _simulations.take(limit).toList();
  }
}

typedef SimulationProvider = PenyediaSimulasi;
