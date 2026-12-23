# Kebijakan Keamanan

## Versi yang didukung

Perbaikan keamanan diterima untuk branch `main` (versi 1.0.x).

## Melaporkan kerentanan

Jangan membuka issue publik yang memuat detail eksploitasi, token, atau kredensial.
Gunakan fitur **Security → Report a vulnerability** (GitHub Security Advisories) pada repositori ini, atau hubungi maintainer melalui GitHub. Sertakan versi, langkah reproduksi, dan dampak yang terlihat. Laporan akan ditinjau sebelum perbaikan dirilis.

## Cakupan keamanan

Yang sudah diterapkan dan diuji pada API Laravel:

- Autentikasi token Laravel Sanctum; token disimpan di klien dengan key `ecofeed_token`.
- Otorisasi kepemilikan data: pengguna hanya dapat mengakses kolam, bahan, formula, simulasi, dan log miliknya sendiri.
- Validasi masukan, pembatasan percobaan login/registrasi (10 permintaan/menit per IP), dan pembatasan API (120 permintaan/menit).
- CORS memakai daftar origin yang diatur lewat `CORS_ALLOWED_ORIGINS`.
- Password tidak pernah disimpan di perangkat; sisa penyimpanan autentikasi versi lama dibersihkan saat aplikasi dibuka.

## Batasan yang perlu diketahui

- Aplikasi Flutter saat ini memakai API untuk autentikasi, sedangkan data operasional (kolam, bahan, simulasi, log) disimpan lokal per pengguna di perangkat melalui `SharedPreferences`. Data tersebut belum disinkronkan ke server dan tidak dienkripsi.
- Token disimpan di `SharedPreferences`; untuk perangkat produksi sebaiknya gunakan penyimpanan terenkripsi (misalnya keystore/platform secure storage).
- Belum ada verifikasi email, reset password mandiri, 2FA, atau audit log admin.
- Akun demo pada seeder (`demo@ecofeed.test` / `password123`) hanya untuk pengembangan lokal.

## Sebelum deploy produksi

1. Salin `.env.example` ke `.env`, atur `APP_ENV=production`, `APP_DEBUG=false`, dan `APP_KEY` acak.
2. Ganti/hapus akun demo, gunakan password kuat, dan aktifkan HTTPS di belakang reverse proxy.
3. Isi `CORS_ALLOWED_ORIGINS` hanya dengan origin web yang benar-benar dipakai.
4. Jangan mengandalkan SQLite demo untuk data publik; gunakan database terkelola dengan backup.
5. Jangan pernah meng-commit `.env`, `auth.json`, atau dump database.
