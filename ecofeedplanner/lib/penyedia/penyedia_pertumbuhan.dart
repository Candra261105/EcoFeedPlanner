import 'package:flutter/material.dart';

import '../layanan/layanan_kalkulator_pakan.dart';
import '../layanan/penyimpanan_data_lokal.dart';
import '../model/model_log_pertumbuhan.dart';

class PenyediaPertumbuhan with ChangeNotifier {
  List<ModelLogPertumbuhan> _logs = [];
  bool _isLoading = false;
  String? _error;

  List<ModelLogPertumbuhan> get logs => _logs;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadLogs(int userId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final key = LocalDataStore.instance.userScope(userId.toString(), 'growth_logs');
      final records = await LocalDataStore.instance.readJsonList(key);
      _logs = records.map(ModelLogPertumbuhan.fromJson).toList();
      _logs.sort((a, b) => a.date.compareTo(b.date));

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveLog(ModelLogPertumbuhan log) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final key = LocalDataStore.instance.userScope(log.userId.toString(), 'growth_logs');
      final records = await LocalDataStore.instance.readJsonList(key);
      final existing = records
          .map(ModelLogPertumbuhan.fromJson)
          .where((item) => item.pondId == log.pondId)
          .toList()
        ..sort((a, b) => a.date.compareTo(b.date));

      double previousWeight = 0;
      double growthIncreaseKg = 0;
      double? fcr;

      if (existing.isNotEmpty) {
        final previous = existing.last;
        previousWeight = previous.averageWeight;
        final deltaWeight = log.averageWeight - previous.averageWeight;
        growthIncreaseKg = deltaWeight <= 0
            ? 0
            : FeedCalculatorService.calculateBiomass(
                log.aliveFishCount,
                deltaWeight,
              );
        if (growthIncreaseKg > 0) {
          fcr = log.totalFeedUsed / growthIncreaseKg;
        }
      }

      final biomass = FeedCalculatorService.calculateBiomass(
        log.aliveFishCount,
        log.averageWeight,
      );

      final nextId = records.isEmpty
          ? DateTime.now().millisecondsSinceEpoch
          : records
                  .map((item) => (item['id'] as num?)?.toInt() ?? 0)
                  .fold<int>(0, (maxId, id) => id > maxId ? id : maxId) +
              1;

      final saved = log.copyWith(
        id: nextId,
        previousAverageWeight: previousWeight,
        growthIncreaseKg: growthIncreaseKg,
        biomass: biomass,
        fcr: fcr,
      );

      records.add(saved.toJson());
      await LocalDataStore.instance.writeJsonList(key, records);
      await loadLogs(log.userId);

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

  List<ModelLogPertumbuhan> logsForPond(int pondId) {
    return _logs.where((log) => log.pondId == pondId).toList();
  }

  Map<String, dynamic> evaluateLatestForPond(int pondId) {
    final pondLogs = logsForPond(pondId)..sort((a, b) => a.date.compareTo(b.date));
    if (pondLogs.length < 2) {
      return {
        'status': 'insufficient_data',
        'message': 'Butuh minimal 2 log pertumbuhan untuk evaluasi',
      };
    }

    final current = pondLogs.last;
    final previous = pondLogs[pondLogs.length - 2];
    final deltaWeight = current.averageWeight - previous.averageWeight;
    final growthIncreaseKg = deltaWeight <= 0
        ? 0
        : FeedCalculatorService.calculateBiomass(
            current.aliveFishCount,
            deltaWeight,
          );
    final fcr = growthIncreaseKg > 0 ? current.totalFeedUsed / growthIncreaseKg : null;

    return {
      'status': FeedCalculatorService.getFCRInterpretation(fcr),
      'fcr': fcr,
      'growthIncreaseKg': growthIncreaseKg,
      'current': current,
      'previous': previous,
    };
  }
}

typedef GrowthProvider = PenyediaPertumbuhan;
