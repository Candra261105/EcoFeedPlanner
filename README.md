# EcoFeed Planner

[![CI](https://github.com/Candra261105/EcoFeedPlanner/actions/workflows/ci.yml/badge.svg)](https://github.com/Candra261105/EcoFeedPlanner/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

Aplikasi Flutter + REST API Laravel untuk membantu pembudidaya mencatat kolam, menghitung perkiraan kebutuhan pakan dari biomassa, membandingkan biaya pakan pabrik dengan campuran bahan lokal, serta memantau pertumbuhan dan estimasi FCR.

> Data pada screenshot adalah **data demo yang dimuat lokal** untuk keperluan dokumentasi, bukan data kolam nyata.

## Tampilan aplikasi

| Halaman masuk (desktop) | Beranda (desktop) |
| --- | --- |
| <img src="docs/screenshots/login-desktop.png" alt="Halaman masuk EcoFeed Planner dengan foto kolam dan formulir email serta kata sandi" width="420"> | <img src="docs/screenshots/beranda-desktop.png" alt="Beranda EcoFeed Planner menampilkan ringkasan kolam, simulasi, grafik pertumbuhan per kolam, dan grafik penghematan" width="420"> |

| Beranda (mobile) | Data kolam | Kalkulator pakan | Simulasi biaya |
| --- | --- | --- | --- |
| <img src="docs/screenshots/beranda-mobile.png" alt="Beranda EcoFeed Planner pada layar ponsel" width="180"> | <img src="docs/screenshots/kolam-mobile.png" alt="Daftar kolam pada layar ponsel" width="180"> | <img src="docs/screenshots/kalkulator-mobile.png" alt="Kalkulator pakan pada layar ponsel" width="180"> | <img src="docs/screenshots/simulasi-mobile.png" alt="Formulir simulasi biaya pada layar ponsel" width="180"> |

Semua screenshot diambil dari aplikasi web hasil build (`flutter build web --release`) yang terhubung ke API lokal dengan database demo terpisah.

## Fitur

- **Autentikasi terhubung API** — daftar, masuk, pulihkan sesi lewat `GET /api/user`, dan keluar dengan mencabut token Sanctum. Token disimpan di `SharedPreferences` dengan key `ecofeed_token`; kata sandi tidak pernah disimpan di perangkat dan sisa penyimpanan versi lama dibersihkan.
- **Manajemen kolam** — nama kolam, jenis ikan, jumlah ekor, umur (hari), bobot rata-rata (gram), target panen, harga jual estimasi (Rp/kg), dan catatan.
- **Kalkulator pakan** — menghitung biomassa dan kebutuhan pakan harian dari persentase pakan yang dimasukkan pengguna.
- **Daftar bahan pakan bawaan** — 6 bahan dummy dengan kategori, harga per kg, perkiraan protein kasar (%), dan catatan. Harga/kandungan dapat disesuaikan.
- **Simulasi biaya pakan** — membandingkan pakan pabrik dengan campuran bahan (total komposisi wajib 100%), menampilkan biaya harian, persentase penghematan, dan estimasi penghematan 30 hari.
- **Log pertumbuhan dan evaluasi** — mencatat bobot rata-rata, jumlah ikan hidup/mati, total pakan terpakai, dan catatan; menghitung estimasi FCR serta status efisiensi.
- **Dashboard** — ringkasan jumlah kolam, estimasi pakan harian, biaya harian, estimasi hemat, grafik pertumbuhan per kolam, grafik penghematan, dan log terbaru.

## Struktur repositori

```text
.
├── ecofeed-api/          # REST API Laravel 13 + Sanctum + tes PHPUnit
├── ecofeedplanner/       # Aplikasi Flutter (Android, iOS, web, desktop)
├── docs/screenshots/     # Screenshot aplikasi nyata
├── .github/workflows/    # CI: tes API, Pint, analyze, tes Flutter, build web
├── SECURITY.md           # Kebijakan dan batasan keamanan
└── LICENSE               # MIT
```

## Menjalankan secara lokal

Prasyarat yang diuji: PHP 8.3 (ekstensi `mbstring`, `pdo_sqlite`/`pdo_mysql`, `xml`, `curl`, `zip`), Composer 2, dan Flutter stable (Dart 3.12+). Pengujian terakhir memakai PHP 8.3.6 dan Flutter 3.50.4/Dart 3.14.4.

### 1. API Laravel

```bash
cd ecofeed-api
composer install
cp .env.example .env
php artisan key:generate
touch database/database.sqlite
php artisan migrate --seed
php artisan serve --host=127.0.0.1 --port=8000
```

Konfigurasi default memakai SQLite di `database/database.sqlite`. Untuk MySQL, ubah `DB_CONNECTION=mysql` beserta kredensial di `.env`. Default CORS mengizinkan `http://localhost:8080` dan `http://127.0.0.1:8080`; ubah lewat `CORS_ALLOWED_ORIGINS` bila port web berbeda.

Seeder pengembangan membuat akun `demo@ecofeed.test` / `password123` dan data contoh.

### 2. Aplikasi Flutter

```bash
cd ecofeedplanner
flutter pub get
flutter run -d chrome --web-port=8080 --dart-define=ALAMAT_API=http://127.0.0.1:8000/api
```

- Android Emulator: `flutter run --dart-define=ALAMAT_API=http://10.0.2.2:8000/api`
- Perangkat/browser lain: arahkan `ALAMAT_API` ke alamat API yang dapat dijangkau dan tambahkan origin web ke `CORS_ALLOWED_ORIGINS`.
- Build web: `flutter build web --release --dart-define=ALAMAT_API=http://127.0.0.1:8000/api`

## Pengujian

Dari folder masing-masing:

```bash
# ecofeed-api
php artisan test        # 10 tes, 42 assertion
./vendor/bin/pint --test

# ecofeedplanner
flutter analyze --no-fatal-infos
flutter test            # 6 tes (termasuk 5 tes autentikasi dengan MockClient)
```

Catatan: Flutter 3.50.4 menampilkan info `deprecated_member_use` untuk `package:flutter/material.dart` di semua file; belum dimigrasikan ke `package:material_ui/material_ui.dart`, sehingga CI memakai `--no-fatal-infos`. Tidak ada error/warning lain.

## Satuan, asumsi, dan batasan nutrisi

- **Bobot ikan** memakai satuan **gram**; **biomassa** dalam **kg**:
  `biomassa (kg) = jumlah ekor × bobot rata-rata (g) / 1000`.
- **Kebutuhan pakan** dalam **kg/hari**:
  `biomassa (kg) × persentase pakan (%) / 100`.
  Dashboard memakai asumsi **3% biomassa per hari** untuk ringkasan; angka ini hanya default estimasi, bukan rekomendasi umum.
- **Harga** memakai **Rupiah per kg**. Estimasi penghematan 30 hari = `(biaya pakan pabrik harian − biaya campuran harian) × 30`. Perhitungan belum memasukkan biaya tenaga kerja, pengolahan, transportasi, penyusutan, atau pakan terbuang.
- **FCR** dihitung sebagai estimasi: total pakan yang dicatat pada log (kg) dibagi pertambahan biomassa (kg) dari selisih bobot rata-rata terhadap log sebelumnya di kolam yang sama. Nilai ini sensitif terhadap interval pencatatan dan akurasi sampling.
- **Protein kasar** pada daftar bahan hanya informasi dummy (persentase). Kalkulator biaya **tidak** menyeimbangkan protein, energi, mineral, atau asam amino dan tidak menjamin formulasi layak secara nutrisi. Ganti harga/kandungan dengan data lokal yang terverifikasi dan konsultasikan dengan penyuluh atau ahli nutrisi akuakultur sebelum dipakai di produksi.

## Batasan arsitektur dan keamanan

- Aplikasi Flutter saat ini memakai API untuk **autentikasi** saja. Data kolam, bahan, simulasi, dan log pertumbuhan disimpan **lokal di perangkat** (per pengguna, melalui `SharedPreferences`) dan belum tersinkron ke API. API Laravel sudah menyediakan CRUD terkait beserta tesnya, tetapi layar Flutter belum memakainya.
- Token disimpan di `SharedPreferences` (`ecofeed_token`), belum di secure storage. Untuk produksi gunakan penyimpanan terenkripsi platform.
- API menerapkan Sanctum, kepemilikan data per pengguna, validasi masukan, rate limit login/registrasi 10/menit, rate limit API 120/menit, dan CORS berbasis whitelist. Lihat [SECURITY.md](SECURITY.md) untuk batasan dan checklist produksi.
- Belum ada verifikasi email, reset password mandiri, atau 2FA.

## Kontributor

- **Arnzl** (`arzatrpl@gmail.com`) — pengembang awal EcoFeed Planner.
- **Candra261105** — maintainer repositori.

## Lisensi dan atribusi aset

Kode proyek ini dilisensikan di bawah [MIT License](LICENSE) © 2026 Arnzl dan Candra261105. Aset pihak ketiga memiliki lisensi/sumber terpisah:

| Aset | Sumber | Lisensi / catatan |
| --- | --- | --- |
| `ecofeedplanner/assets/images/kolam.jpg` | [Aerial View of Aquaculture Fields — Pexels photo 18574670](https://www.pexels.com/photo/aerial-view-of-aquaculture-fields-18574670/) oleh **Dat Tae Studio** | [Pexels License](https://www.pexels.com/license/) — gratis dipakai dan dimodifikasi (di-crop/diberi overlay); atribusi tidak wajib tetapi dicantumkan. Tidak boleh dijual sebagai salinan stok mentah atau menyiratkan dukungan fotografer. |
| `ecofeedplanner/assets/fonts/Jakarta.ttf` | **Plus Jakarta Sans** — The Plus Jakarta Sans Project Authors (Tokotype), https://github.com/tokotype/PlusJakartaSans | [SIL Open Font License 1.1](ecofeedplanner/assets/fonts/OFL.txt) |
| Referensi arah visual | [Dairy Farm Management Mobile App UI Design](https://www.behance.net/gallery/187496733/Dairy-Farm-Management-Mobile-App-UI-Design) | Hanya inspirasi adaptasi nuansa pertanian/peternakan ke budidaya kolam; tidak menyalin layout, ikon, atau aset mentah. |

Fotografer dan pembuat font tidak memberikan dukungan atau afiliasi terhadap proyek ini.
