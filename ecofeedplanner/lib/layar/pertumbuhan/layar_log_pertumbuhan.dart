import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../komponen/keadaan_kosong.dart';
import '../../komponen/tombol_kustom.dart';
import '../../komponen/widget_memuat.dart';
import '../../model/model_kolam.dart';
import '../../model/model_log_pertumbuhan.dart';
import '../../penyedia/penyedia_autentikasi.dart';
import '../../penyedia/penyedia_kolam.dart';
import '../../penyedia/penyedia_pertumbuhan.dart';

class GrowthLogScreen extends StatefulWidget {
  final int? selectedPondId;

  const GrowthLogScreen({super.key, this.selectedPondId});

  @override
  State<GrowthLogScreen> createState() => _GrowthLogScreenState();
}

class _GrowthLogScreenState extends State<GrowthLogScreen> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  final _aliveController = TextEditingController();
  final _deadController = TextEditingController(text: '0');
  final _feedController = TextEditingController();
  final _noteController = TextEditingController();
  DateTime _date = DateTime.now();
  int? _selectedPondId;

  @override
  void initState() {
    super.initState();
    _selectedPondId = widget.selectedPondId;
  }

  @override
  void dispose() {
    _weightController.dispose();
    _aliveController.dispose();
    _deadController.dispose();
    _feedController.dispose();
    _noteController.dispose();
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

    final messenger = ScaffoldMessenger.of(context);
    final pond = _selectedPond(context.read<PondProvider>().ponds);
    if (pond == null) return;

    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final log = ModelLogPertumbuhan(
      id: 0,
      userId: user.id,
      pondId: pond.id,
      pondName: pond.pondName,
      formulaId: 0,
      formulaName: 'Manual',
      date: _date,
      averageWeight: double.parse(_weightController.text),
      aliveFishCount: int.parse(_aliveController.text),
      deadFishCount: int.parse(_deadController.text),
      totalFeedUsed: double.parse(_feedController.text),
      biomass: 0,
      note: _noteController.text.trim(),
    );

    final growthProvider = context.read<GrowthProvider>();
    final success = await growthProvider.saveLog(log);
    if (!mounted) return;

    if (success) {
      messenger.showSnackBar(const SnackBar(content: Text('Log pertumbuhan tersimpan')));
      _weightController.clear();
      _feedController.clear();
      _noteController.clear();
      _deadController.text = '0';
      _date = DateTime.now();
      setState(() {});
    } else {
      messenger.showSnackBar(SnackBar(content: Text(growthProvider.error ?? 'Gagal menyimpan log')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final pondProvider = context.watch<PondProvider>();
    final growthProvider = context.watch<GrowthProvider>();
    final ponds = pondProvider.ponds;
    final pond = _selectedPond(ponds);
    if (pond != null && _aliveController.text.isEmpty) {
      _aliveController.text = pond.fishCount.toString();
    }
    final latestLogs = pond == null ? const <ModelLogPertumbuhan>[] : growthProvider.logsForPond(pond.id);

    return Scaffold(
      appBar: AppBar(title: const Text('Log Pertumbuhan')),
      body: pondProvider.isLoading || growthProvider.isLoading
          ? const LoadingWidget(label: 'Menyiapkan log...')
          : ponds.isEmpty
              ? const EmptyState(
                  title: 'Belum ada kolam',
                  message: 'Tambah kolam dulu untuk mencatat log pertumbuhan.',
                  icon: Icons.receipt_long_outlined,
                )
              : RefreshIndicator(
                  onRefresh: () async {
                    final user = context.read<AuthProvider>().currentUser;
                    if (user != null) {
                      await context.read<GrowthProvider>().loadLogs(user.id);
                    }
                  },
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        child: Padding(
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
                                      .map((item) => DropdownMenuItem(value: item.id, child: Text('${item.pondName} - ${item.fishType}')))
                                      .toList(),
                                  onChanged: (value) {
                                    ModelKolam? selected;
                                    for (final item in ponds) {
                                      if (item.id == value) {
                                        selected = item;
                                        break;
                                      }
                                    }
                                    setState(() {
                                      _selectedPondId = value;
                                      if (selected != null) {
                                        _aliveController.text = selected.fishCount.toString();
                                      }
                                    });
                                  },
                                ),
                                const SizedBox(height: 16),
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text('Tanggal'),
                                  subtitle: Text(DateFormat('dd MMMM yyyy', 'id_ID').format(_date)),
                                  trailing: const Icon(Icons.calendar_month_outlined),
                                  onTap: () async {
                                    final picked = await showDatePicker(
                                      context: context,
                                      initialDate: _date,
                                      firstDate: DateTime(2020),
                                      lastDate: DateTime.now(),
                                    );
                                    if (picked != null) setState(() => _date = picked);
                                  },
                                ),
                                const SizedBox(height: 8),
                                _numberField(_weightController, 'Bobot rata-rata (gram)', Icons.scale_outlined, decimal: true),
                                const SizedBox(height: 16),
                                _numberField(_aliveController, 'Ikan hidup', Icons.pets_outlined),
                                const SizedBox(height: 16),
                                _numberField(_deadController, 'Ikan mati', Icons.warning_amber_outlined, allowZero: true),
                                const SizedBox(height: 16),
                                _numberField(_feedController, 'Total pakan mingguan (kg)', Icons.grass_outlined, decimal: true),
                                const SizedBox(height: 16),
                                TextFormField(
                                  controller: _noteController,
                                  maxLines: 3,
                                  decoration: const InputDecoration(labelText: 'Catatan', border: OutlineInputBorder()),
                                ),
                                const SizedBox(height: 20),
                                CustomButton(
                                  label: 'Simpan Log',
                                  onPressed: _save,
                                  icon: Icons.save_outlined,
                                  isLoading: growthProvider.isLoading,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text('Riwayat Terbaru', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      if (latestLogs.isEmpty)
                        const EmptyState(
                          title: 'Belum ada log',
                          message: 'Simpan log untuk melihat riwayat di sini.',
                          icon: Icons.history,
                        )
                      else
                        ...latestLogs.reversed.take(5).map(
                              (log) => Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                child: ListTile(
                                  title: Text(DateFormat('dd MMM yyyy', 'id_ID').format(log.date)),
                                  subtitle: Text('${log.averageWeight.toStringAsFixed(0)} g • ${log.aliveFishCount} hidup • FCR ${log.fcr?.toStringAsFixed(2) ?? '-'}'),
                                ),
                              ),
                            ),
                    ],
                  ),
                ),
    );
  }

  Widget _numberField(TextEditingController controller, String label, IconData icon, {bool decimal = false, bool allowZero = false}) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      inputFormatters: decimal ? null : [FilteringTextInputFormatter.digitsOnly],
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon), border: const OutlineInputBorder()),
      validator: (value) {
        final parsed = decimal ? double.tryParse(value ?? '') : int.tryParse(value ?? '');
        if (value == null || value.isEmpty || parsed == null) return 'Field wajib diisi';
        if (allowZero ? parsed < 0 : parsed <= 0) return 'Field wajib diisi';
        return null;
      },
    );
  }
}
