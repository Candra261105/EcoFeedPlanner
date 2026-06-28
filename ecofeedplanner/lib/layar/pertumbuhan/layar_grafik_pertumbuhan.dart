import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../komponen/keadaan_kosong.dart';
import '../../model/model_log_pertumbuhan.dart';
import '../../penyedia/penyedia_autentikasi.dart';
import '../../penyedia/penyedia_kolam.dart';
import '../../penyedia/penyedia_pertumbuhan.dart';

class GrowthChartScreen extends StatefulWidget {
  const GrowthChartScreen({super.key});

  @override
  State<GrowthChartScreen> createState() => _GrowthChartScreenState();
}

class _GrowthChartScreenState extends State<GrowthChartScreen> {
  int? _selectedPondId;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final user = context.read<AuthProvider>().currentUser;
      if (user != null) {
        await Future.wait([
          context.read<PondProvider>().loadUserPonds(user.id),
          context.read<GrowthProvider>().loadLogs(user.id),
        ]);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ponds = context.watch<PondProvider>().ponds;
    final logs = context.watch<GrowthProvider>().logs;
    final selectedPondId = ponds.isEmpty
        ? null
        : ponds.any((pond) => pond.id == _selectedPondId)
            ? _selectedPondId!
            : ponds.first.id;
    final pondLogs = selectedPondId == null
        ? const <ModelLogPertumbuhan>[]
        : (logs.where((log) => log.pondId == selectedPondId).toList()
          ..sort((a, b) => a.date.compareTo(b.date)));

    return Scaffold(
      appBar: AppBar(title: const Text('Grafik Pertumbuhan')),
      body: ponds.isEmpty
          ? const EmptyState(
              title: 'Belum ada kolam',
              message: 'Tambah kolam dan log pertumbuhan dulu.',
              icon: Icons.show_chart,
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                DropdownButtonFormField<int>(
                  initialValue: selectedPondId,
                  decoration: const InputDecoration(labelText: 'Pilih Kolam', border: OutlineInputBorder()),
                  items: ponds
                      .map((pond) => DropdownMenuItem(value: pond.id, child: Text(pond.pondName)))
                      .toList(),
                  onChanged: (value) => setState(() => _selectedPondId = value),
                ),
                const SizedBox(height: 20),
                if (pondLogs.isEmpty)
                  const EmptyState(
                    title: 'Belum ada log pertumbuhan',
                    message: 'Tambahkan log mingguan untuk menampilkan grafik.',
                    icon: Icons.show_chart_outlined,
                  )
                else ...[
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(height: 260, child: LineChart(_growthChart(pondLogs))),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Ringkasan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          Text('Log: ${pondLogs.length}'),
                          Text('Awal: ${pondLogs.first.averageWeight.toStringAsFixed(0)} g'),
                          Text('Terakhir: ${pondLogs.last.averageWeight.toStringAsFixed(0)} g'),
                          Text('Tanggal terakhir: ${DateFormat('dd MMM yyyy', 'id_ID').format(pondLogs.last.date)}'),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  LineChartData _growthChart(List<ModelLogPertumbuhan> logs) {
    final spots = logs.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble(), entry.value.averageWeight);
    }).toList();

    return LineChartData(
      gridData: const FlGridData(show: true),
      borderData: FlBorderData(show: true),
      titlesData: FlTitlesData(
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 42,
            getTitlesWidget: (value, meta) => Text('${value.toInt()}'),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index < 0 || index >= logs.length) return const SizedBox.shrink();
              return Text(DateFormat('dd/MM').format(logs[index].date), style: const TextStyle(fontSize: 10));
            },
          ),
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: Colors.teal,
          barWidth: 3,
          dotData: const FlDotData(show: true),
        ),
      ],
    );
  }
}
