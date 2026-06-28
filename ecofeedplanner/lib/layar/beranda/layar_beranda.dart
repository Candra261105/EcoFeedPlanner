import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../komponen/kartu_beranda.dart';
import '../../komponen/keadaan_kosong.dart';
import '../../model/model_simulasi_pakan.dart';
import '../../penyedia/penyedia_autentikasi.dart';
import '../../penyedia/penyedia_kolam.dart';
import '../../penyedia/penyedia_pertumbuhan.dart';
import '../../penyedia/penyedia_simulasi.dart';
import '../../utilitas/pembantu_mata_uang.dart';
import '../bahan/layar_daftar_bahan.dart';
import '../cuaca/layar_cuaca_kolam.dart';
import '../evaluasi/layar_evaluasi_efisiensi.dart';
import '../kolam/layar_daftar_kolam.dart';
import '../pertumbuhan/layar_grafik_pertumbuhan.dart';
import '../pertumbuhan/layar_log_pertumbuhan.dart';
import '../simulasi/layar_simulasi_pakan.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  Future<void> _reload() async {
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return;

    await Future.wait([
      context.read<PondProvider>().loadUserPonds(user.id),
      context.read<SimulationProvider>().loadSimulations(user.id),
      context.read<GrowthProvider>().loadLogs(user.id),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final ponds = context.watch<PondProvider>().ponds;
    final simulations = context.watch<SimulationProvider>().simulations;
    final logs = context.watch<GrowthProvider>().logs;

    final latestByPond = <int, ModelSimulasiPakan>{};
    for (final simulation in simulations) {
      latestByPond.putIfAbsent(simulation.pondId, () => simulation);
    }

    final totalPonds = ponds.length;
    final totalDailyFeed = ponds.fold<double>(0, (sum, pond) => sum + pond.calculateDailyFeed(3.0));
    final totalDailyCost = latestByPond.values.fold<double>(0, (sum, item) => sum + (item.mixCost > 0 ? item.mixCost : item.dailyAlternativeCost));
    final totalSaving = latestByPond.values.fold<double>(0, (sum, item) => sum + item.dailySaving);

    final recentLogs = List.of(logs)..sort((a, b) => a.date.compareTo(b.date));
    final chartLogs = recentLogs.length > 6 ? recentLogs.sublist(recentLogs.length - 6) : recentLogs;
    final chartSimulations = latestByPond.values.toList();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('EcoFeed Planner'),
            Text(
              'Selamat datang, ${auth.currentUser?.name ?? 'Pembudidaya'}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    colors: [Colors.teal.shade700, Colors.green.shade600, Colors.blue.shade700],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(Icons.water_drop, color: Colors.white, size: 34),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Pantau pakan lebih cepat',
                            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Kolam, bahan alternatif, simulasi, dan FCR tersaji dalam satu layar.',
                            style: TextStyle(color: Colors.white.withValues(alpha: 0.88)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.08,
                children: [
                  DashboardCard(
                    title: 'Total Kolam',
                    value: '$totalPonds',
                    subtitle: 'Kolam aktif',
                    icon: Icons.water_drop_outlined,
                    color: Colors.blue,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PondListScreen())),
                  ),
                  DashboardCard(
                    title: 'Pakan Hari Ini',
                    value: '${totalDailyFeed.toStringAsFixed(1)} kg',
                    subtitle: 'Estimasi kebutuhan',
                    icon: Icons.grass_outlined,
                    color: Colors.green,
                  ),
                  DashboardCard(
                    title: 'Biaya Harian',
                    value: CurrencyHelper.format(totalDailyCost),
                    subtitle: 'Simulasi campuran',
                    icon: Icons.payments_outlined,
                    color: Colors.orange,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FeedSimulationScreen())),
                  ),
                  DashboardCard(
                    title: 'Estimasi Hemat',
                    value: CurrencyHelper.format(totalSaving),
                    subtitle: 'Dari simulasi terbaru',
                    icon: Icons.savings_outlined,
                    color: Colors.purple,
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EfficiencyEvaluationScreen())),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const Text('Grafik Pertumbuhan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              if (chartLogs.isEmpty)
                const EmptyState(
                  title: 'Belum ada log',
                  message: 'Tambahkan log pertumbuhan untuk melihat grafik.',
                  icon: Icons.show_chart,
                )
              else
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(height: 250, child: LineChart(_growthChart(chartLogs))),
                  ),
                ),
              const SizedBox(height: 20),
              const Text('Grafik Penghematan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              if (chartSimulations.isEmpty)
                const EmptyState(
                  title: 'Belum ada simulasi',
                  message: 'Buat simulasi biaya agar grafik penghematan tampil.',
                  icon: Icons.savings,
                )
              else
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(height: 250, child: BarChart(_savingChart(chartSimulations))),
                  ),
                ),
              const SizedBox(height: 20),
              const Text('Akses Cepat', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _QuickAction(label: 'Bahan', icon: Icons.inventory_2_outlined, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MaterialListScreen()))),
                  _QuickAction(label: 'Cuaca', icon: Icons.cloud_outlined, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LayarCuacaKolam()))),
                  _QuickAction(label: 'Log', icon: Icons.receipt_long_outlined, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const GrowthLogScreen()))),
                  _QuickAction(label: 'Grafik', icon: Icons.show_chart_outlined, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const GrowthChartScreen()))),
                  _QuickAction(label: 'Evaluasi', icon: Icons.fact_check_outlined, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EfficiencyEvaluationScreen()))),
                  _QuickAction(label: 'Simulasi', icon: Icons.handshake_outlined, onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FeedSimulationScreen()))),
                ],
              ),
              const SizedBox(height: 20),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Log Terbaru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      if (recentLogs.isEmpty)
                        Text('Belum ada data pertumbuhan.', style: TextStyle(color: Colors.grey.shade600))
                      else
                        ...recentLogs.reversed.take(3).map(
                              (log) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: Colors.green.withValues(alpha: 0.12),
                                      child: const Icon(Icons.grain, color: Colors.green),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(log.pondName, style: const TextStyle(fontWeight: FontWeight.w700)),
                                          Text(
                                            '${DateFormat('dd MMM yyyy', 'id_ID').format(log.date)} • ${log.averageWeight.toStringAsFixed(0)} g',
                                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  LineChartData _growthChart(List logs) {
    final spots = logs.asMap().entries.map((entry) => FlSpot(entry.key.toDouble(), (entry.value.averageWeight as num).toDouble())).toList();

    return LineChartData(
      gridData: const FlGridData(show: true),
      borderData: FlBorderData(show: true),
      titlesData: FlTitlesData(
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 44,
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
          barWidth: 3,
          color: Colors.green,
          dotData: const FlDotData(show: true),
        ),
      ],
    );
  }

  BarChartData _savingChart(List<ModelSimulasiPakan> simulations) {
    final bars = simulations.asMap().entries.map((entry) {
      return BarChartGroupData(
        x: entry.key,
        barRods: [
          BarChartRodData(
            toY: entry.value.dailySaving,
            width: 18,
            borderRadius: BorderRadius.circular(6),
            color: Colors.teal,
          ),
        ],
      );
    }).toList();

    return BarChartData(
      borderData: FlBorderData(show: true),
      gridData: const FlGridData(show: true),
      barGroups: bars,
      titlesData: FlTitlesData(
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 44,
            getTitlesWidget: (value, meta) => Text('${(value / 1000).toStringAsFixed(0)}k'),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (value, meta) {
              final index = value.toInt();
              if (index < 0 || index >= simulations.length) return const SizedBox.shrink();
              return Text(simulations[index].pondName, style: const TextStyle(fontSize: 10));
            },
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickAction({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onPressed: onTap,
    );
  }
}
