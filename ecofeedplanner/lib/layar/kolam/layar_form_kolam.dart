import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../komponen/kolom_teks_kustom.dart';
import '../../komponen/tombol_kustom.dart';
import '../../model/model_kolam.dart';
import '../../penyedia/penyedia_autentikasi.dart';
import '../../penyedia/penyedia_kolam.dart';

class PondFormScreen extends StatefulWidget {
  final ModelKolam? pond;

  const PondFormScreen({super.key, this.pond});

  @override
  State<PondFormScreen> createState() => _PondFormScreenState();
}

class _PondFormScreenState extends State<PondFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _fishTypeController = TextEditingController();
  final _fishCountController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _targetController = TextEditingController();
  final _noteController = TextEditingController();

  bool get _editing => widget.pond != null;

  @override
  void initState() {
    super.initState();
    final pond = widget.pond;
    if (pond != null) {
      _nameController.text = pond.pondName;
      _fishTypeController.text = pond.fishType;
      _fishCountController.text = pond.fishCount.toString();
      _ageController.text = pond.fishAge.toString();
      _weightController.text = pond.averageWeight.toStringAsFixed(0);
      _targetController.text = pond.targetHarvestWeightGram.toStringAsFixed(0);
      _noteController.text = pond.note;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _fishTypeController.dispose();
    _fishCountController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _targetController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    final user = auth.currentUser;
    if (user == null) return;

    final pond = ModelKolam(
      id: widget.pond?.id ?? 0,
      userId: user.id,
      pondName: _nameController.text.trim(),
      fishType: _fishTypeController.text.trim(),
      fishCount: int.parse(_fishCountController.text),
      fishAge: int.parse(_ageController.text),
      averageWeight: double.parse(_weightController.text),
      targetHarvestDay: 0,
      estimatedPricePerKg: 0,
      note: _noteController.text.trim(),
      targetHarvestWeightGram: double.parse(_targetController.text),
      createdAt: widget.pond?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final provider = context.read<PondProvider>();
    final success = _editing ? await provider.updatePond(pond.id, pond) : await provider.addPond(pond);

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_editing ? 'Kolam diperbarui' : 'Kolam ditambahkan')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Gagal menyimpan kolam')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PondProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit Kolam' : 'Tambah Kolam')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  CustomTextField(
                    controller: _nameController,
                    label: 'Nama Kolam',
                    icon: Icons.label_outline,
                    validator: (value) => value == null || value.isEmpty ? 'Nama kolam wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _fishTypeController,
                    label: 'Jenis Ikan',
                    icon: Icons.pets_outlined,
                    validator: (value) => value == null || value.isEmpty ? 'Jenis ikan wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _fishCountController,
                    label: 'Jumlah Ikan',
                    icon: Icons.numbers,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Jumlah ikan wajib diisi';
                      if (int.tryParse(value) == null || int.parse(value) <= 0) return 'Jumlah ikan harus lebih dari 0';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _ageController,
                    label: 'Umur Ikan (hari)',
                    icon: Icons.calendar_month_outlined,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Umur ikan wajib diisi';
                      if (int.tryParse(value) == null || int.parse(value) < 0) return 'Umur ikan tidak valid';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _weightController,
                    label: 'Bobot Rata-rata (gram)',
                    icon: Icons.scale_outlined,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Bobot wajib diisi';
                      if (double.tryParse(value) == null || double.parse(value) <= 0) return 'Bobot harus lebih dari 0';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _targetController,
                    label: 'Target Bobot Panen (gram)',
                    icon: Icons.flag_outlined,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Target bobot wajib diisi';
                      if (double.tryParse(value) == null || double.parse(value) <= 0) return 'Target bobot harus lebih dari 0';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _noteController,
                    label: 'Catatan',
                    icon: Icons.notes_outlined,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),
                  CustomButton(
                    label: _editing ? 'Perbarui Kolam' : 'Simpan Kolam',
                    onPressed: _save,
                    isLoading: provider.isLoading,
                    icon: Icons.save_outlined,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
