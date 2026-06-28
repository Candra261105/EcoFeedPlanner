import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../komponen/tombol_kustom.dart';
import '../../komponen/widget_memuat.dart';
import '../../penyedia/penyedia_cuaca.dart';

class LayarCuacaKolam extends StatefulWidget {
  const LayarCuacaKolam({super.key});

  @override
  State<LayarCuacaKolam> createState() => _LayarCuacaKolamState();
}

class _LayarCuacaKolamState extends State<LayarCuacaKolam> {
  final _latitudeController = TextEditingController(text: '-6.2');
  final _longitudeController = TextEditingController(text: '106.816666');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PenyediaCuaca>().muatCuaca();
    });
  }

  @override
  void dispose() {
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  Future<void> _muat() async {
    final latitude = double.tryParse(_latitudeController.text);
    final longitude = double.tryParse(_longitudeController.text);
    if (latitude == null || longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Latitude dan longitude harus valid')));
      return;
    }
    await context.read<PenyediaCuaca>().muatCuaca(latitude: latitude, longitude: longitude);
  }

  @override
  Widget build(BuildContext context) {
    final penyedia = context.watch<PenyediaCuaca>();
    final cuaca = penyedia.cuaca;

    return Scaffold(
      appBar: AppBar(title: const Text('Cuaca Kolam')),
      body: penyedia.sedangMemuat && cuaca == null
          ? const WidgetMemuat(label: 'Mengambil cuaca dari Open-Meteo...')
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text('Lokasi Kolam', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _latitudeController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                          decoration: const InputDecoration(labelText: 'Latitude', border: OutlineInputBorder()),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _longitudeController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                          decoration: const InputDecoration(labelText: 'Longitude', border: OutlineInputBorder()),
                        ),
                        const SizedBox(height: 14),
                        TombolKustom(
                          label: 'Perbarui Cuaca',
                          onPressed: _muat,
                          isLoading: penyedia.sedangMemuat,
                          icon: Icons.cloud_sync_outlined,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (penyedia.error != null)
                  Card(
                    color: Colors.red.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(penyedia.error!, style: TextStyle(color: Colors.red.shade700)),
                    ),
                  ),
                if (cuaca != null)
                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: Colors.blue.withValues(alpha: 0.12),
                                child: const Icon(Icons.cloud_outlined, color: Colors.blue),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(cuaca.kondisi, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                                    Text(DateFormat('dd MMM yyyy HH:mm', 'id_ID').format(cuaca.waktu)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          _baris('Suhu', '${cuaca.suhuCelsius.toStringAsFixed(1)} C'),
                          _baris('Hujan', '${cuaca.curahHujanMm.toStringAsFixed(1)} mm'),
                          _baris('Angin', '${cuaca.kecepatanAnginKmh.toStringAsFixed(1)} km/jam'),
                          const Divider(height: 28),
                          const Text('Rekomendasi Pakan', style: TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          Text(cuaca.rekomendasiPakan),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _baris(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label), Text(value, style: const TextStyle(fontWeight: FontWeight.w700))],
      ),
    );
  }
}
