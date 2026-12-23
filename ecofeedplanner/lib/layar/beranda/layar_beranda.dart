import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../komponen/kartu_beranda.dart';
import '../../komponen/keadaan_kosong.dart';
import '../../model/model_log_pertumbuhan.dart';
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
    final chartLogs = recentLogs;
    final chartSimulations = latestByPond.values.toList();
    final chartPonds = <int, String>{};
    for (final log in chartLogs) {
      chartPonds.putIfAbsent(log.pondId, () => log.pondName);
    }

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
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              Container(
                width: double.infinity,
                height: 172,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset('assets/images/kolam.jpg', fit: BoxFit.cover),
                    const ColoredBox(color: Color(0x99173F35)),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'RINGKASAN HARI INI',
                            style: TextStyle(
                              color: Color(0xFFD8E8A6),
                              fontSize: 10,
                              letterSpacing: 2,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$totalPonds kolam • ${simulations.length} simulasi',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Perkiraan kebutuhan pakan ${totalDailyFeed.toStringAsFixed(1)} kg/hari.',
                                style: const TextStyle(color: Color(0xFFE5EDDC), fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final lebar = constraints.maxWidth >= 900;
                  return GridView.count(
                    crossAxisCount: lebar ? 4 : 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: lebar ? 1.38 : 1.08,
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
                  );
                },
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (chartPonds.length > 1) ...[
                          Wrap(
                            spacing: 16,
                            runSpacing: 6,
                            children: [
                              for (final entry in chartPonds.entries)
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 10,
                                      height: 10,
                                      decoration: BoxDecoration(
                                        color: _chartColors[chartPonds.keys.toList().indexOf(entry.key) % _chartColors.length],
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(entry.value, style: const TextStyle(fontSize: 12, color: Color(0xFF566357))),
                                  ],
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                        SizedBox(height: 230, child: LineChart(_growthChart(chartLogs))),
                      ],
                    ),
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
        ),
      ),
    );
  }

  static const _chartColors = [
    Color(0xFF1E4D3E),
    Color(0xFFB4532A),
    Color(0xFF567047),
    Color(0xFF8A6A2F),
  ];

  LineChartData _growthChart(List<ModelLogPertumbuhan> logs) {
    final uniqueDates = <DateTime>{};
    for (final log in logs) {
      uniqueDates.add(DateTime(log.date.year, log.date.month, log.date.day));
    }
    final allDates = uniqueDates.toList()..sort();
    final dates = allDates.length > 6 ? allDates.sublist(allDates.length - 6) : allDates;

    final byPond = <int, List<ModelLogPertumbuhan>>{};
    for (final log in logs) {
      byPond.putIfAbsent(log.pondId, () => []).add(log);
    }

    var maxWeight = 0.0;
    final lines = <LineChartBarData>[];
    var colorIndex = 0;
    for (final pondLogs in byPond.values) {
      final spots = <FlSpot>[];
      for (final log in pondLogs) {
        final day = DateTime(log.date.year, log.date.month, log.date.day);
        final index = dates.indexOf(day);
        if (index < 0) continue;
        final weight = log.averageWeight.toDouble();
        if (weight > maxWeight) maxWeight = weight;
        spots.add(FlSpot(index.toDouble(), weight));
      }
      if (spots.isEmpty) continue;
      spots.sort((a, b) => a.x.compareTo(b.x));
      lines.add(
        LineChartBarData(
          spots: spots,
          isCurved: true,
          preventCurveOverShooting: true,
          barWidth: 3,
          color: _chartColors[colorIndex % _chartColors.length],
          dotData: const FlDotData(show: true),
        ),
      );
      colorIndex++;
    }

    final maxY = maxWeight <= 0 ? 100.0 : (((maxWeight * 1.15) / 50).ceil() * 50).toDouble();
    final yInterval = maxY <= 100 ? 25.0 : 50.0;
    const labelStyle = TextStyle(fontSize: 10, color: Color(0xFF687366));

    return LineChartData(
      minX: 0,
      maxX: (dates.length - 1).clamp(1, 12).toDouble(),
      minY: 0,
      maxY: maxY,
      gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: yInterval),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 44,
            interval: yInterval,
            getTitlesWidget: (value, meta) => Text('${value.toInt()} g', style: labelStyle),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 28,
            interval: 1,
            getTitlesWidget: (value, meta) {
              final index = value.round();
              if ((value - index).abs() > 0.01 || index < 0 || index >= dates.length) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(DateFormat('dd/MM').format(dates[index]), style: labelStyle),
              );
            },
          ),
        ),
      ),
      lineBarsData: lines,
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
      avatar: Icon(icon, size: 17, color: const Color(0xFF1E4D3E)),
      label: Text(label),
      labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF173F35)),
      backgroundColor: const Color(0xFFFFFDF7),
      side: const BorderSide(color: Color(0xFFDDD9CC)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      onPressed: onTap,
    );
  }
}
