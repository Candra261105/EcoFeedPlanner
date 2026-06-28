import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../penyedia/penyedia_autentikasi.dart';
import '../penyedia/penyedia_bahan.dart';
import '../penyedia/penyedia_kolam.dart';
import '../penyedia/penyedia_pertumbuhan.dart';
import '../penyedia/penyedia_simulasi.dart';
import 'bahan/layar_daftar_bahan.dart';
import 'beranda/layar_beranda.dart';
import 'cuaca/layar_cuaca_kolam.dart';
import 'kalkulator/layar_kalkulator_pakan.dart';
import 'kolam/layar_daftar_kolam.dart';
import 'profil/layar_profil.dart';
import 'simulasi/layar_simulasi_pakan.dart';

class HomeShellScreen extends StatefulWidget {
  const HomeShellScreen({super.key});

  @override
  State<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends State<HomeShellScreen> {
  int _index = 0;
  bool _loaded = false;

  final List<Widget> _tabs = const [
    DashboardScreen(),
    PondListScreen(),
    FeedCalculatorScreen(),
    FeedSimulationScreen(),
    LayarCuacaKolam(),
    ProfileScreen(),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final auth = context.read<AuthProvider>();
      final user = auth.currentUser;
      if (user == null) return;

      await Future.wait([
        context.read<PenyediaKolam>().loadUserPonds(user.id),
        context.read<PenyediaBahan>().loadMaterials(),
        context.read<PenyediaSimulasi>().loadSimulations(user.id),
        context.read<PenyediaPertumbuhan>().loadLogs(user.id),
      ]);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) {
          setState(() {
            _index = value;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.water_drop_outlined), label: 'Kolam'),
          NavigationDestination(icon: Icon(Icons.calculate_outlined), label: 'Kalkulator'),
          NavigationDestination(icon: Icon(Icons.splitscreen_outlined), label: 'Simulasi'),
          NavigationDestination(icon: Icon(Icons.cloud_outlined), label: 'Cuaca'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
      floatingActionButton: _index == 0
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const MaterialListScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.inventory_2_outlined),
              label: const Text('Bahan'),
            )
          : null,
    );
  }
}
