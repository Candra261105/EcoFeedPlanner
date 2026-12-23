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
          fontFamily: 'Jakarta',
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1E4D3E),
            primary: const Color(0xFF1E4D3E),
            secondary: const Color(0xFFB4532A),
            surface: const Color(0xFFFFFDF7),
          ),
          scaffoldBackgroundColor: const Color(0xFFF4F1E8),
          appBarTheme: const AppBarTheme(
            elevation: 0,
            centerTitle: false,
            foregroundColor: Color(0xFF173F35),
            backgroundColor: Color(0xFFF4F1E8),
            titleTextStyle: TextStyle(
              fontFamily: 'Jakarta',
              color: Color(0xFF173F35),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          cardTheme: CardThemeData(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFFE1DDD0)),
            ),
            color: const Color(0xFFFFFDF7),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFFFFFDF7),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFD5D2C6)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF1E4D3E), width: 1.5),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF1E4D3E),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E4D3E),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          navigationBarTheme: const NavigationBarThemeData(
            backgroundColor: Color(0xFFFFFDF7),
            indicatorColor: Color(0xFFDCE8D2),
            height: 68,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            labelTextStyle: WidgetStatePropertyAll(
              TextStyle(fontFamily: 'Jakarta', fontSize: 10, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
