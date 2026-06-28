import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../komponen/keadaan_kosong.dart';
import '../../penyedia/penyedia_kolam.dart';
import '../../penyedia/penyedia_pertumbuhan.dart';

class EfficiencyEvaluationScreen extends StatefulWidget {
  const EfficiencyEvaluationScreen({super.key});

  @override
  State<EfficiencyEvaluationScreen> createState() => _EfficiencyEvaluationScreenState();
}

class _EfficiencyEvaluationScreenState extends State<EfficiencyEvaluationScreen> {
  int? _selectedPondId;

  @override
  Widget build(BuildContext context) {
    final ponds = context.watch<PondProvider>().ponds;
    final growth = context.watch<GrowthProvider>();
    final pondId = _selectedPondId ?? (ponds.isNotEmpty ? ponds.first.id : null);

    if (ponds.isEmpty) {
      return const Scaffold(
        body: EmptyState(
          title: 'Belum ada kolam',
          message: 'Tambahkan kolam dan log pertumbuhan untuk evaluasi FCR.',
          icon: Icons.fact_check_outlined,
        ),
      );
    }

    final result = pondId == null ? null : growth.evaluateLatestForPond(pondId);

    return Scaffold(
      appBar: AppBar(title: const Text('Evaluasi Efisiensi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<int>(
            initialValue: pondId,
            decoration: const InputDecoration(labelText: 'Pilih Kolam', border: OutlineInputBorder()),
            items: ponds
                .map((pond) => DropdownMenuItem(value: pond.id, child: Text(pond.pondName)))
                .toList(),
            onChanged: (value) => setState(() => _selectedPondId = value),
          ),
          const SizedBox(height: 20),
          if (result == null || result['status'] == 'insufficient_data')
            const EmptyState(
              title: 'Data belum cukup',
              message: 'Minimal 2 log pertumbuhan diperlukan untuk menghitung FCR.',
              icon: Icons.monitor_heart_outlined,
            )
          else
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result['status']?.toString() ?? '-',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    _row('FCR', result['fcr'] == null ? '-' : result['fcr'].toStringAsFixed(2)),
                    _row('Pertambahan biomassa', '${(result['growthIncreaseKg'] as double).toStringAsFixed(2)} kg'),
                    const SizedBox(height: 12),
                    const Text('Saran', style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(_suggestion(result['fcr'] as double?)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label), Text(value, style: const TextStyle(fontWeight: FontWeight.w700))],
      ),
    );
  }

  String _suggestion(double? fcr) {
    if (fcr == null) return '-';
    if (fcr < 1.2) return 'Sangat efisien. Pertahankan komposisi pakan saat ini.';
    if (fcr < 1.5) return 'Cukup efisien. Pantau bobot dan mortalitas secara rutin.';
    if (fcr < 2.0) return 'Boros. Evaluasi komposisi bahan dan kualitas pakan.';
    return 'Perlu evaluasi. Cek pertumbuhan, sisa pakan, dan kualitas air.';
  }
}
