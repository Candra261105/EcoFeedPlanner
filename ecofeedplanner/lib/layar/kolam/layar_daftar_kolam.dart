import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../komponen/keadaan_kosong.dart';
import '../../komponen/widget_memuat.dart';
import '../../penyedia/penyedia_autentikasi.dart';
import '../../penyedia/penyedia_kolam.dart';
import '../../penyedia/penyedia_pertumbuhan.dart';
import '../../penyedia/penyedia_simulasi.dart';
import '../kalkulator/layar_kalkulator_pakan.dart';
import '../pertumbuhan/layar_log_pertumbuhan.dart';
import '../simulasi/layar_simulasi_pakan.dart';
import 'layar_form_kolam.dart';

class PondListScreen extends StatefulWidget {
  const PondListScreen({super.key});

  @override
  State<PondListScreen> createState() => _PondListScreenState();
}

class _PondListScreenState extends State<PondListScreen> {
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return;
    await context.read<PondProvider>().loadUserPonds(user.id);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PondProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Data Kolam')),
      body: provider.isLoading
          ? const LoadingWidget(label: 'Memuat kolam...')
          : provider.ponds.isEmpty
              ? EmptyState(
                  title: 'Belum ada kolam',
                  message: 'Tambahkan data kolam untuk mulai menghitung pakan.',
                  icon: Icons.water_drop_outlined,
                  buttonText: 'Tambah Kolam',
                  onButtonPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PondFormScreen())),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.ponds.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final pond = provider.ponds[index];
                      return Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  CircleAvatar(
                                    backgroundColor: Colors.green.withValues(alpha: 0.14),
                                    child: const Icon(Icons.water_drop, color: Colors.green),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(pond.pondName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                                        Text('${pond.fishType} • ${pond.fishCount} ekor', style: TextStyle(color: Colors.grey.shade600)),
                                      ],
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    onSelected: (value) async {
                                      if (value == 'edit') {
                                        await Navigator.of(context).push(MaterialPageRoute(builder: (_) => PondFormScreen(pond: pond)));
                                        if (!mounted) return;
                                        await _load();
                                        return;
                                      }
                                      if (value == 'delete') {
                                        final user = context.read<AuthProvider>().currentUser;
                                        final simulationProvider = context.read<SimulationProvider>();
                                        final growthProvider = context.read<GrowthProvider>();
                                        final success = await provider.deletePond(pond.id);
                                        if (!mounted) return;
                                        if (success && user != null) {
                                          await Future.wait([
                                            simulationProvider.loadSimulations(user.id),
                                            growthProvider.loadLogs(user.id),
                                          ]);
                                        }
                                      }
                                    },
                                    itemBuilder: (context) => const [
                                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                                      PopupMenuItem(value: 'delete', child: Text('Hapus')),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  _chip('Umur ${pond.fishAge} hari'),
                                  _chip('Bobot ${pond.averageWeight.toStringAsFixed(0)} g'),
                                  _chip('Target ${pond.targetHarvestWeightGram.toStringAsFixed(0)} g'),
                                  _chip('Biomassa ${pond.biomass.toStringAsFixed(1)} kg'),
                                ],
                              ),
                              if (pond.note.isNotEmpty) ...[
                                const SizedBox(height: 10),
                                Text(pond.note, style: TextStyle(color: Colors.grey.shade700)),
                              ],
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => FeedCalculatorScreen(selectedPondId: pond.id))),
                                    icon: const Icon(Icons.calculate_outlined, size: 18),
                                    label: const Text('Kalkulator'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => FeedSimulationScreen(selectedPondId: pond.id))),
                                    icon: const Icon(Icons.splitscreen_outlined, size: 18),
                                    label: const Text('Simulasi'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => GrowthLogScreen(selectedPondId: pond.id))),
                                    icon: const Icon(Icons.receipt_long_outlined, size: 18),
                                    label: const Text('Log'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PondFormScreen())),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kolam'),
      ),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.blueGrey.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12)),
    );
  }
}
