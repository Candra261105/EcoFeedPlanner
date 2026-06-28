import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'layar/layar_pembuka.dart';
import 'layanan/penyimpanan_data_lokal.dart';
import 'penyedia/penyedia_autentikasi.dart';
import 'penyedia/penyedia_bahan.dart';
import 'penyedia/penyedia_cuaca.dart';
import 'penyedia/penyedia_kolam.dart';
import 'penyedia/penyedia_pertumbuhan.dart';
import 'penyedia/penyedia_simulasi.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize date formatting for Indonesian locale
  await initializeDateFormatting('id_ID', null);
  await PenyimpananDataLokal.instance.init();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PenyediaAutentikasi()),
        ChangeNotifierProvider(create: (_) => PenyediaKolam()),
        ChangeNotifierProvider(create: (_) => PenyediaBahan()),
        ChangeNotifierProvider(create: (_) => PenyediaCuaca()),
        ChangeNotifierProvider(create: (_) => PenyediaSimulasi()),
        ChangeNotifierProvider(create: (_) => PenyediaPertumbuhan()),
      ],
      child: MaterialApp(
        title: 'EcoFeed Planner',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.teal,
            primary: Colors.teal.shade700,
            secondary: Colors.green.shade600,
          ),
          scaffoldBackgroundColor: const Color(0xFFF5FAF7),
          appBarTheme: AppBarTheme(
            elevation: 0,
            centerTitle: false,
            foregroundColor: Colors.white,
            backgroundColor: Colors.teal.shade700,
          ),
          cardTheme: CardThemeData(
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            color: Colors.white,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.teal.shade700, width: 1.5),
            ),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
