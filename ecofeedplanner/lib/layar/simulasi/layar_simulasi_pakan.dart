import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../komponen/keadaan_kosong.dart';
import '../../komponen/tombol_kustom.dart';
import '../../komponen/widget_memuat.dart';
import '../../layanan/layanan_kalkulator_pakan.dart';
import '../../model/model_bahan_pakan.dart';
import '../../model/model_kolam.dart';
import '../../model/model_simulasi_pakan.dart';
import '../../penyedia/penyedia_autentikasi.dart';
import '../../penyedia/penyedia_bahan.dart';
import '../../penyedia/penyedia_kolam.dart';
import '../../penyedia/penyedia_simulasi.dart';
import '../bahan/layar_daftar_bahan.dart';
import 'layar_riwayat_simulasi.dart';

class FeedSimulationScreen extends StatefulWidget {
  final int? selectedPondId;

  const FeedSimulationScreen({super.key, this.selectedPondId});

  @override
  State<FeedSimulationScreen> createState() => _FeedSimulationScreenState();
}

class _FeedSimulationScreenState extends State<FeedSimulationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _factoryPriceController = TextEditingController(text: '12000');
  final _feedPercentageController = TextEditingController(text: '3');
  final _noteController = TextEditingController();

  int? _selectedPondId;
  final List<_MaterialRow> _rows = [];

  @override
  void initState() {
    super.initState();
    _selectedPondId = widget.selectedPondId;
    _rows.add(_MaterialRow());
    _rows.add(_MaterialRow());
  }

  @override
  void dispose() {
    _factoryPriceController.dispose();
    _feedPercentageController.dispose();
    _noteController.dispose();
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  ModelKolam? _selectedPond(List<ModelKolam> ponds) {
    if (ponds.isEmpty) return null;
    final id = _selectedPondId ?? ponds.first.id;
    for (final pond in ponds) {
      if (pond.id == id) return pond;
    }
    return ponds.first;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final ponds = context.read<PondProvider>().ponds;
    final pond = _selectedPond(ponds);
    if (pond == null) return;

    final materialProvider = context.read<MaterialProvider>();
    final selectedMaterials = <ModelBahanSimulasi>[];
    double totalPercentage = 0;

    for (final row in _rows) {
      if (row.materialId == null) continue;
      final material = materialProvider.byId(row.materialId!);
      if (material == null) continue;

      final percentage = double.tryParse(row.percentageController.text) ?? 0;
      totalPercentage += percentage;
      if (percentage <= 0) continue;

      selectedMaterials.add(
        ModelBahanSimulasi(
          materialId: material.id,
          materialName: material.name,
          percentage: percentage,
          pricePerKg: material.pricePerKg,
          costPerDay: 0,
        ),
      );
    }

    if (selectedMaterials.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pilih minimal satu bahan')));
      return;
    }

    if ((totalPercentage - 100).abs() > 0.01) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Total persentase bahan harus 100%')));
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final simulationProvider = context.read<SimulationProvider>();
    final factoryPrice = double.parse(_factoryPriceController.text);
    final feedPercentage = double.parse(_feedPercentageController.text);
    final dailyFeedKg = FeedCalculatorService.calculateDailyFeedKg(pond.biomass, feedPercentage);
    final costedMaterials = selectedMaterials
        .map(
          (material) => ModelBahanSimulasi(
            materialId: material.materialId,
            materialName: material.materialName,
            percentage: material.percentage,
            pricePerKg: material.pricePerKg,
            costPerDay: dailyFeedKg * material.percentage / 100 * material.pricePerKg,
          ),
        )
        .toList();
    final mixPricePerKg = FeedCalculatorService.calculateMixedPricePerKg(costedMaterials);
    final factoryCost = FeedCalculatorService.calculateFactoryCost(dailyFeedKg, factoryPrice);
    final mixCost = FeedCalculatorService.calculateMixedDailyCost(dailyFeedKg, costedMaterials);
    final saving = FeedCalculatorService.calculateSaving(factoryCost, mixCost);
    final savingPercent = FeedCalculatorService.calculateSavingPercent(factoryCost, mixCost);

    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return;

    final simulation = ModelSimulasiPakan(
      id: 0,
      userId: user.id,
      pondId: pond.id,
      pondName: pond.pondName,
      formulaId: 0,
      formulaName: 'Campuran Alternatif',
      biomassKg: pond.biomass,
      feedPercentage: feedPercentage,
      dailyFeedKg: dailyFeedKg,
      factoryFeedPrice: factoryPrice,
      alternativeFeedPrice: mixPricePerKg,
      factoryCost: factoryCost,
      mixCost: mixCost,
      dailySaving: saving,
      monthlySaving: saving * 30,
      savingPercent: savingPercent,
      materials: costedMaterials,
      note: _noteController.text.trim(),
      createdAt: DateTime.now(),
    );

    final success = await simulationProvider.saveSimulation(simulation);

    if (!mounted) return;

    if (success) {
      _showResult(simulation);
    } else {
      messenger.showSnackBar(SnackBar(content: Text(simulationProvider.error ?? 'Gagal menyimpan simulasi')));
    }
  }

  void _showResult(ModelSimulasiPakan simulation) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hasil Simulasi'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _resultRow('Biomassa', '${simulation.biomassKg.toStringAsFixed(2)} kg'),
              _resultRow('Pakan Harian', '${simulation.dailyFeedKg.toStringAsFixed(2)} kg'),
              _resultRow('Harga campuran', 'Rp ${simulation.alternativeFeedPrice.toStringAsFixed(0)}/kg'),
              _resultRow('Biaya pabrik', 'Rp ${simulation.factoryCost.toStringAsFixed(0)}'),
              _resultRow('Biaya campuran', 'Rp ${simulation.mixCost.toStringAsFixed(0)}'),
              _resultRow('Hemat harian', 'Rp ${simulation.dailySaving.toStringAsFixed(0)}'),
              _resultRow('Hemat %', '${simulation.savingPercent.toStringAsFixed(1)}%'),
              const SizedBox(height: 10),
              const Text('Bahan dipakai', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              ...simulation.materials.map((material) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text('${material.materialName} ${material.percentage.toStringAsFixed(0)}%'),
                  )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Widget _resultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label), Text(value, style: const TextStyle(fontWeight: FontWeight.w700))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pondProvider = context.watch<PondProvider>();
    final materialProvider = context.watch<MaterialProvider>();
    final ponds = pondProvider.ponds;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulasi Biaya'),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SimulationHistoryScreen())),
            icon: const Icon(Icons.history),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MaterialListScreen())),
            icon: const Icon(Icons.inventory_2_outlined),
          ),
        ],
      ),
      body: pondProvider.isLoading || materialProvider.isLoading
          ? const LoadingWidget(label: 'Menyiapkan data simulasi...')
          : ponds.isEmpty
              ? const EmptyState(
                  title: 'Belum ada kolam',
                  message: 'Tambahkan kolam dulu sebelum simulasi biaya.',
                  icon: Icons.splitscreen_outlined,
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DropdownButtonFormField<int>(
                          initialValue: _selectedPondId ?? ponds.first.id,
                          decoration: const InputDecoration(labelText: 'Pilih Kolam', border: OutlineInputBorder()),
                          items: ponds
                              .map(
                                (pond) => DropdownMenuItem(
                                  value: pond.id,
                                  child: Text('${pond.pondName} - ${pond.fishType}'),
                                ),
                              )
                              .toList(),
                          onChanged: (value) => setState(() => _selectedPondId = value),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _feedPercentageController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'Persentase Pakan', border: OutlineInputBorder(), suffixText: '%'),
                          validator: (value) {
                            final parsed = double.tryParse(value ?? '');
                            if (parsed == null || parsed <= 0) return 'Persentase tidak valid';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _factoryPriceController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: 'Harga Pakan Pabrik/kg', border: OutlineInputBorder(), prefixText: 'Rp '),
                          validator: (value) {
                            final parsed = double.tryParse(value ?? '');
                            if (parsed == null || parsed <= 0) return 'Harga pabrik tidak valid';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        ..._rows.asMap().entries.map(
                              (entry) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _MaterialRowField(
                                  index: entry.key,
                                  row: entry.value,
                                  materials: materialProvider.materials,
                                  onRemove: _rows.length > 1
                                      ? () {
                                          setState(() {
                                            entry.value.dispose();
                                            _rows.removeAt(entry.key);
                                          });
                                        }
                                      : null,
                                ),
                              ),
                            ),
                        TextButton.icon(
                          onPressed: () {
                            setState(() => _rows.add(_MaterialRow()));
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Tambah Bahan'),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _noteController,
                          maxLines: 3,
                          decoration: const InputDecoration(labelText: 'Catatan simulasi', border: OutlineInputBorder()),
                        ),
                        const SizedBox(height: 20),
                        Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Builder(
                              builder: (context) {
                                final pond = _selectedPond(ponds);
                                if (pond == null) return const Text('Pilih kolam untuk melihat ringkasan.');
                                final feedPct = double.tryParse(_feedPercentageController.text) ?? 0;
                                final dailyFeed = FeedCalculatorService.calculateDailyFeedKg(pond.biomass, feedPct);
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Ringkasan Kolam', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                                    const SizedBox(height: 8),
                                    Text('Biomassa: ${pond.biomass.toStringAsFixed(2)} kg'),
                                    Text('Pakan harian: ${dailyFeed.toStringAsFixed(2)} kg'),
                                    Text('Target panen: ${pond.targetHarvestWeightGram.toStringAsFixed(0)} gram'),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        CustomButton(
                          label: 'Hitung & Simpan Simulasi',
                          onPressed: _save,
                          icon: Icons.calculate_outlined,
                          isLoading: context.watch<SimulationProvider>().isLoading,
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}

class _MaterialRow {
  int? materialId;
  final TextEditingController percentageController = TextEditingController(text: '50');

  void dispose() {
    percentageController.dispose();
  }
}

class _MaterialRowField extends StatelessWidget {
  final int index;
  final _MaterialRow row;
  final List<ModelBahanPakan> materials;
  final VoidCallback? onRemove;

  const _MaterialRowField({
    required this.index,
    required this.row,
    required this.materials,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    if (row.materialId == null && materials.isNotEmpty) {
      row.materialId = materials[index % materials.length].id;
    }

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: DropdownButtonFormField<int>(
            initialValue: row.materialId,
            decoration: InputDecoration(
              labelText: 'Bahan ${index + 1}',
              border: const OutlineInputBorder(),
            ),
            items: materials
                .map(
                  (material) => DropdownMenuItem(
                    value: material.id,
                    child: Text(material.name),
                  ),
                )
                .toList(),
            onChanged: (value) => row.materialId = value,
            validator: (value) => value == null ? 'Pilih bahan' : null,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: TextFormField(
            controller: row.percentageController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: '%', border: OutlineInputBorder()),
            validator: (value) {
              final parsed = double.tryParse(value ?? '');
              if (parsed == null || parsed <= 0) return 'Invalid';
              return null;
            },
          ),
        ),
        if (onRemove != null) ...[
          const SizedBox(width: 8),
          IconButton(onPressed: onRemove, icon: const Icon(Icons.delete_outline)),
        ],
      ],
    );
  }
}
