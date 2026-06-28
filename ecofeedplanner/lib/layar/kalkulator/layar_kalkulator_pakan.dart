import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../komponen/keadaan_kosong.dart';
import '../../model/model_kolam.dart';
import '../../penyedia/penyedia_kolam.dart';

class FeedCalculatorScreen extends StatefulWidget {
  final int? selectedPondId;

  const FeedCalculatorScreen({super.key, this.selectedPondId});

  @override
  State<FeedCalculatorScreen> createState() => _FeedCalculatorScreenState();
}

class _FeedCalculatorScreenState extends State<FeedCalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _percentageController = TextEditingController(text: '3');
  int? _selectedPondId;
  ModelKolam? _resultPond;

  @override
  void initState() {
    super.initState();
    _selectedPondId = widget.selectedPondId;
  }

  @override
  void dispose() {
    _percentageController.dispose();
    super.dispose();
  }

  void _calculate() {
    if (!_formKey.currentState!.validate()) return;

    final ponds = context.read<PondProvider>().ponds;
    if (ponds.isEmpty) return;

    final selectedId = _selectedPondId ?? ponds.first.id;
    ModelKolam? pond;
    for (final item in ponds) {
      if (item.id == selectedId) {
        pond = item;
        break;
      }
    }
    if (pond == null) return;

    setState(() {
      _selectedPondId = pond?.id;
      _resultPond = pond;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ponds = context.watch<PondProvider>().ponds;
    final pond = _resultPond;

    return Scaffold(
      appBar: AppBar(title: const Text('Kalkulator Pakan')),
      body: ponds.isEmpty
          ? const EmptyState(
              title: 'Belum ada kolam',
              message: 'Tambahkan kolam dulu agar kalkulator bisa dipakai.',
              icon: Icons.calculate_outlined,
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
                            (item) => DropdownMenuItem(
                              value: item.id,
                              child: Text('${item.pondName} - ${item.fishType}'),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedPondId = value;
                          _resultPond = null;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _percentageController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Persentase Pakan', border: OutlineInputBorder(), suffixText: '%'),
                      validator: (value) {
                        final parsed = double.tryParse(value ?? '');
                        if (parsed == null || parsed <= 0) return 'Masukkan persentase yang valid';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _calculate,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Text('Hitung Kebutuhan'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (pond != null)
                      Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Hasil Kalkulator', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                              const SizedBox(height: 12),
                              _row('Biomassa', '${pond.biomass.toStringAsFixed(2)} kg'),
                              _row('Kebutuhan pakan', '${pond.calculateDailyFeed(double.tryParse(_percentageController.text) ?? 0).toStringAsFixed(2)} kg/hari'),
                              _row('Detail', '${pond.fishCount} ekor x ${pond.averageWeight.toStringAsFixed(0)} gram'),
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

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
