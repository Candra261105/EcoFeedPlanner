import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../penyedia/penyedia_autentikasi.dart';
import '../autentikasi/layar_masuk.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _pilihFotoProfil(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final penyediaAutentikasi = context.read<PenyediaAutentikasi>();
    const jenisGambar = XTypeGroup(
      label: 'Gambar',
      extensions: ['jpg', 'jpeg', 'png', 'webp'],
    );

    final file = await openFile(acceptedTypeGroups: [jenisGambar]);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final ekstensi = file.name.split('.').last.toLowerCase();
    final mime = switch (ekstensi) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };
    final dataGambar = 'data:$mime;base64,${base64Encode(bytes)}';

    final berhasil = await penyediaAutentikasi.updateFotoProfil(dataGambar);
    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text(berhasil ? 'Foto profil berhasil disimpan' : penyediaAutentikasi.error ?? 'Gagal menyimpan foto')),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final penyedia = context.read<AuthProvider>();
    try {
      await penyedia.signOut();
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Logout belum berhasil. Periksa koneksi lalu coba lagi.')),
      );
      return;
    }
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final dataFoto = user?.pathFotoProfil;
    final adaFoto = dataFoto != null && dataFoto.startsWith('data:image/');
    final bytesFoto = adaFoto ? base64Decode(dataFoto.split(',').last) : null;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 48,
                      backgroundColor: Colors.green.withValues(alpha: 0.15),
                      backgroundImage: bytesFoto != null ? MemoryImage(bytesFoto) : null,
                      child: adaFoto
                          ? null
                          : Text(
                              (user?.name.isNotEmpty ?? false) ? user!.name[0].toUpperCase() : 'E',
                              style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
                            ),
                    ),
                    Material(
                      color: Colors.teal,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _pilihFotoProfil(context),
                        child: const Padding(
                          padding: EdgeInsets.all(8),
                          child: Icon(Icons.camera_alt_outlined, color: Colors.white, size: 18),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () => _pilihFotoProfil(context),
                  icon: const Icon(Icons.image_outlined),
                  label: const Text('Ubah Foto Profil'),
                ),
                Text(user?.name ?? '-', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text(user?.email ?? '-', style: TextStyle(color: Colors.grey.shade600)),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _logout(context),
                    icon: const Icon(Icons.logout),
                    label: const Text('Logout'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
