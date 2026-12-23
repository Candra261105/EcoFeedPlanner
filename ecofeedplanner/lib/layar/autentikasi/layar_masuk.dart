import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../komponen/kolom_teks_kustom.dart';
import '../../komponen/tombol_kustom.dart';
import '../../komponen/sampul_kolam.dart';
import '../../penyedia/penyedia_autentikasi.dart';
import '../kerangka_utama.dart';
import 'layar_daftar.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<PenyediaAutentikasi>();
    final success = await auth.signIn(
      _emailController.text.trim(),
      _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeShellScreen()),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(auth.error ?? 'Login gagal')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<PenyediaAutentikasi>();

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(builder: (context, constraints) {
          final lebar = constraints.maxWidth >= 850;
          final form = Padding(
            padding: const EdgeInsets.all(28),
            child: Form(
              key: _formKey,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const Text('RUANG KERJA PEMBUDIDAYA',
                  style: TextStyle(fontSize: 10, letterSpacing: 2, color: Color(0xFF567047), fontWeight: FontWeight.w800)),
                const SizedBox(height: 18),
                const Text('Selamat datang\nkembali.', style: TextStyle(fontSize: 36, height: 1.2, fontWeight: FontWeight.w800)),
                const SizedBox(height: 14),
                const Text('Kelola kolam dan hitung pilihan pakanmu dengan lebih tenang.',
                  style: TextStyle(height: 1.8, color: Color(0xFF687366))),
                const SizedBox(height: 32),
                KolomTeksKustom(
                  controller: _emailController, label: 'Email', icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) => value == null || !value.contains('@') ? 'Masukkan email yang valid.' : null,
                ),
                const SizedBox(height: 18),
                KolomTeksKustom(
                  controller: _passwordController, label: 'Kata sandi',
                  icon: Icons.lock_outline, obscureText: true,
                  validator: (value) => value == null || value.isEmpty ? 'Kata sandi wajib diisi.' : null,
                ),
                const SizedBox(height: 28),
                TombolKustom(label: 'Masuk', onPressed: _submit, isLoading: auth.isLoading, icon: Icons.arrow_forward),
                const SizedBox(height: 14),
                TextButton(
                  onPressed: auth.isLoading ? null : () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RegisterScreen())),
                  child: const Text('Belum punya akun? Daftar'),
                ),
                const SizedBox(height: 28),
                const Text('PERENCANAAN PAKAN • CATATAN PERTUMBUHAN',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 9, letterSpacing: 1, color: Color(0xFF687366))),
              ]),
            ),
          );
          return SingleChildScrollView(
            padding: EdgeInsets.all(lebar ? 32 : 16),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: lebar && constraints.maxHeight > 64
                    ? constraints.maxHeight - 64
                    : 0,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1160),
                  child: lebar
                      ? Row(children: [
                          const Expanded(child: SampulKolam(height: 660)),
                          const SizedBox(width: 40),
                          Expanded(child: form),
                        ])
                      : Column(children: [
                          const SampulKolam(height: 290, ringkas: true),
                          form,
                        ]),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
