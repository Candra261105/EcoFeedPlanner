import 'package:flutter/material.dart';
import '../layanan/layanan_autentikasi.dart';
import '../layanan/penyimpanan_data_lokal.dart';
import '../model/model_kolam.dart';

class PenyediaKolam with ChangeNotifier {
  final LayananAutentikasi _authService = LayananAutentikasi();
  List<ModelKolam> _ponds = [];
  bool _isLoading = false;
  String? _error;

  List<ModelKolam> get ponds => _ponds;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadUserPonds([int? userId]) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final currentUser = userId == null ? await _authService.getCurrentUser() : null;
      final resolvedUserId = userId ?? currentUser?.id;
      if (resolvedUserId == null) {
        _ponds = [];
      } else {
        final key = LocalDataStore.instance.userScope(resolvedUserId.toString(), 'ponds');
        final records = await LocalDataStore.instance.readJsonList(key);
        _ponds = records.map(ModelKolam.fromJson).toList();
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addPond(ModelKolam pond) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final key = LocalDataStore.instance.userScope(pond.userId.toString(), 'ponds');
      final records = await LocalDataStore.instance.readJsonList(key);
      final nextId = records.isEmpty
          ? DateTime.now().millisecondsSinceEpoch
          : records
                  .map((item) => (item['id'] as num?)?.toInt() ?? 0)
                  .fold<int>(0, (maxId, id) => id > maxId ? id : maxId) +
              1;

      final saved = ModelKolam(
        id: nextId,
        userId: pond.userId,
        pondName: pond.pondName,
        fishType: pond.fishType,
        fishCount: pond.fishCount,
        fishAge: pond.fishAge,
        averageWeight: pond.averageWeight,
        targetHarvestDay: pond.targetHarvestDay,
        estimatedPricePerKg: pond.estimatedPricePerKg,
        note: pond.note,
        targetHarvestWeightGram: pond.targetHarvestWeightGram,
        createdAt: pond.createdAt,
        updatedAt: DateTime.now(),
      );

      records.add(saved.toJson());
      await LocalDataStore.instance.writeJsonList(key, records);
      await loadUserPonds(pond.userId);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updatePond(int pondId, ModelKolam pond) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final key = LocalDataStore.instance.userScope(pond.userId.toString(), 'ponds');
      final records = await LocalDataStore.instance.readJsonList(key);
      final index = records.indexWhere((item) => (item['id'] as num?)?.toInt() == pondId);
      if (index >= 0) {
        records[index] = pond.copyWith(id: pondId, updatedAt: DateTime.now()).toJson();
        await LocalDataStore.instance.writeJsonList(key, records);
      }
      await loadUserPonds(pond.userId);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deletePond(int pondId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final userId = _ponds.isNotEmpty ? _ponds.first.userId : (await _authService.getCurrentUser())?.id;
      if (userId != null) {
        final key = LocalDataStore.instance.userScope(userId.toString(), 'ponds');
        final records = await LocalDataStore.instance.readJsonList(key);
        records.removeWhere((item) => (item['id'] as num?)?.toInt() == pondId);
        await LocalDataStore.instance.writeJsonList(key, records);

        final simulationKey = LocalDataStore.instance.userScope(userId.toString(), 'simulations');
        final simulations = await LocalDataStore.instance.readJsonList(simulationKey);
        simulations.removeWhere((item) => (item['pond_id'] as num?)?.toInt() == pondId);
        await LocalDataStore.instance.writeJsonList(simulationKey, simulations);

        final growthKey = LocalDataStore.instance.userScope(userId.toString(), 'growth_logs');
        final growthLogs = await LocalDataStore.instance.readJsonList(growthKey);
        growthLogs.removeWhere((item) => (item['pond_id'] as num?)?.toInt() == pondId);
        await LocalDataStore.instance.writeJsonList(growthKey, growthLogs);

        await loadUserPonds(userId);
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<ModelKolam?> getPond(int pondId) async {
    try {
      for (final pond in _ponds) {
        if (pond.id == pondId) {
          return pond;
        }
      }
      return null;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}

typedef PondProvider = PenyediaKolam;
