import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../komponen/keadaan_kosong.dart';
import '../../komponen/widget_memuat.dart';
import '../../penyedia/penyedia_autentikasi.dart';
import '../../penyedia/penyedia_simulasi.dart';
import '../../utilitas/pembantu_mata_uang.dart';

class SimulationHistoryScreen extends StatefulWidget {
  const SimulationHistoryScreen({super.key});

  @override
  State<SimulationHistoryScreen> createState() => _SimulationHistoryScreenState();
}

class _SimulationHistoryScreenState extends State<SimulationHistoryScreen> {
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      await context.read<SimulationProvider>().loadSimulations(user.id);
    }
  }

  Future<void> _deleteSimulation(int simulationId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Simulasi?'),
        content: const Text('Riwayat simulasi ini akan dihapus permanen dari perangkat.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final provider = context.read<SimulationProvider>();
    final messenger = ScaffoldMessenger.of(context);
    await provider.deleteSimulation(user.id, simulationId);
    if (!mounted) return;

    messenger.showSnackBar(const SnackBar(content: Text('Riwayat simulasi dihapus')));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SimulationProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Simulasi')),
      body: provider.isLoading
          ? const LoadingWidget(label: 'Memuat riwayat...')
          : provider.simulations.isEmpty
              ? const EmptyState(
                  title: 'Belum ada simulasi',
                  message: 'Buat simulasi pertama agar riwayat muncul di sini.',
                  icon: Icons.history,
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.simulations.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final simulation = provider.simulations[index];
                      return Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(simulation.pondName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                                  ),
                                  Text(DateFormat('dd MMM', 'id_ID').format(simulation.createdAt)),
                                  PopupMenuButton<String>(
                                    onSelected: (value) {
                                      if (value == 'delete') _deleteSimulation(simulation.id);
                                    },
                                    itemBuilder: (context) => const [
                                      PopupMenuItem(value: 'delete', child: Text('Hapus')),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text('Hemat ${CurrencyHelper.format(simulation.dailySaving)} per hari'),
                              Text('Persentase hemat ${simulation.savingPercent.toStringAsFixed(1)}%'),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: simulation.materials
                                    .map(
                                      (material) => Chip(
                                        label: Text('${material.materialName} ${material.percentage.toStringAsFixed(0)}%'),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
