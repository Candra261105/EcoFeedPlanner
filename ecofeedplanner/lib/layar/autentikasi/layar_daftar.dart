import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../komponen/kolom_teks_kustom.dart';
import '../../komponen/tombol_kustom.dart';
import '../../penyedia/penyedia_autentikasi.dart';
import '../kerangka_utama.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<PenyediaAutentikasi>();
    final success = await auth.register(
      _emailController.text.trim(),
      _passwordController.text,
      _nameController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeShellScreen()),
        (_) => false,
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(auth.error ?? 'Registrasi gagal')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<PenyediaAutentikasi>();

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          elevation: 6,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  const Icon(Icons.person_add_alt_1, size: 56, color: Colors.green),
                  const SizedBox(height: 12),
                  const Text(
                    'Buat akun pembudidaya',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  KolomTeksKustom(
                    controller: _nameController,
                    label: 'Nama',
                    icon: Icons.person_outline,
                    validator: (value) => value == null || value.isEmpty ? 'Nama wajib diisi' : null,
                  ),
                  const SizedBox(height: 16),
                  KolomTeksKustom(
                    controller: _emailController,
                    label: 'Email',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Email wajib diisi';
                      if (!value.contains('@')) return 'Format email tidak valid';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  KolomTeksKustom(
                    controller: _passwordController,
                    label: 'Password',
                    icon: Icons.lock_outline,
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Password wajib diisi';
                      if (value.length < 8) return 'Minimal 8 karakter';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  KolomTeksKustom(
                    controller: _confirmController,
                    label: 'Konfirmasi Password',
                    icon: Icons.lock_reset_outlined,
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Konfirmasi wajib diisi';
                      if (value != _passwordController.text) return 'Password tidak sama';
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  TombolKustom(
                    label: 'Daftar',
                    onPressed: _submit,
                    isLoading: auth.isLoading,
                    icon: Icons.how_to_reg,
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
