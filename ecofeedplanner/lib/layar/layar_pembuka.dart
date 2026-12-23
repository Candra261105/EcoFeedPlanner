import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../penyedia/penyedia_autentikasi.dart';
import 'autentikasi/layar_masuk.dart';
import 'kerangka_utama.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    await context.read<PenyediaAutentikasi>().loadCurrentUser();
    await Future.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;

    final authProvider = Provider.of<PenyediaAutentikasi>(context, listen: false);

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => authProvider.isAuthenticated
            ? const HomeShellScreen()
            : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/kolam.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: ColoredBox(
          color: const Color(0xCC173F35),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.waves, size: 56, color: Color(0xFFD8E8A6)),
                  const SizedBox(height: 20),
                  const Text(
                    'EcoFeed Planner',
                    style: TextStyle(
                      fontFamily: 'Jakarta',
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Perencana pakan ikan dari bahan lokal',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: 'Jakarta', fontSize: 14, color: Color(0xFFE5EDDC)),
                  ),
                  const SizedBox(height: 36),
                  const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(color: Color(0xFFD8E8A6), strokeWidth: 2.4),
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
