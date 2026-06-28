# EcoFeed Planner

Aplikasi Flutter untuk menghitung kebutuhan pakan ikan berbasis limbah pertanian dengan simulasi biaya dan evaluasi efisiensi pakan.

## Fitur Utama

- ✅ Manajemen Data Kolam Budidaya
- ✅ Database Bahan Pakan Alternatif (dengan harga real dari input pengguna atau API)
- ✅ Pembuat Formula Pakan
- ✅ Simulasi Biaya Pakan (Pabrik vs Alternatif)
- ✅ Log Pertumbuhan Ikan Mingguan
- ✅ Grafik Pertumbuhan dan FCR
- ✅ Rekomendasi Otomatis berdasarkan Efisiensi
- ✅ Autentikasi dengan Firebase
- ✅ Database Cloud Firestore

## Teknologi

- **Flutter** - Framework UI cross-platform
- **Firebase Authentication** - Manajemen user
- **Cloud Firestore** - Database real-time
- **FL Chart** - Library grafik
- **Provider** - State management
- **HTTP** - REST API (untuk integrasi harga komoditas)

## Setup Project

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Setup Firebase

**Opsi A: Menggunakan Firebase CLI (Disarankan)**

1. Install Firebase CLI:
```bash
npm install -g firebase-tools
```

2. Login ke Firebase:
```bash
firebase login
```

3. Install FlutterFire CLI:
```bash
dart pub global activate flutterfire_cli
```

4. Konfigurasi Firebase untuk project Flutter:
```bash
flutterfire configure
```

Pilih project Firebase Anda atau buat yang baru. FlutterFire CLI akan otomatis:
- Membuat project Firebase (jika belum ada)
- Mengaktifkan Firebase Authentication dan Firestore
- Men-generate file `firebase_options.dart` dengan konfigurasi yang benar

**Opsi B: Manual Setup**

1. Buat project di [Firebase Console](https://console.firebase.google.com/)
2. Aktifkan **Authentication** (Email/Password)
3. Aktifkan **Cloud Firestore** (mode test atau production)
4. Download konfigurasi untuk Android (`google-services.json`) dan iOS (`GoogleService-Info.plist`)
5. Edit file `lib/firebase_options.dart` dengan API key dan project ID dari Firebase Console

### 3. Konfigurasi Firebase untuk Android

Tambahkan `google-services.json` ke folder `android/app/`

Edit `android/app/build.gradle.kts` dan pastikan ada:
```kotlin
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services") // Tambahkan ini
}
```

Edit `android/build.gradle.kts` dan tambahkan di dependencies:
```kotlin
dependencies {
    classpath("com.google.gms:google-services:4.4.0")
}
```

### 4. Konfigurasi Firebase untuk iOS

Tambahkan `GoogleService-Info.plist` ke folder `ios/Runner/`

### 5. Setup Firestore Rules

Di Firebase Console > Firestore > Rules, gunakan rules berikut:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Ponds collection
    match /ponds/{pondId} {
      allow read, write: if request.auth != null && resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && request.resource.data.userId == request.auth.uid;
    }
    
    // Feed ingredients collection
    match /feed_ingredients/{ingredientId} {
      allow read, write: if request.auth != null && resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && request.resource.data.userId == request.auth.uid;
    }
    
    // Feed formulas collection
    match /feed_formulas/{formulaId} {
      allow read, write: if request.auth != null && resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && request.resource.data.userId == request.auth.uid;
    }
    
    // Feed simulations collection
    match /feed_simulations/{simulationId} {
      allow read, write: if request.auth != null && resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && request.resource.data.userId == request.auth.uid;
    }
    
    // Growth logs collection
    match /growth_logs/{logId} {
      allow read, write: if request.auth != null && resource.data.userId == request.auth.uid;
      allow create: if request.auth != null && request.resource.data.userId == request.auth.uid;
    }
  }
}
```

## Menjalankan Aplikasi

### Debug Mode

```bash
flutter run
```

### Build APK (Android)

```bash
flutter build apk --release
```

File APK akan berada di: `build/app/outputs/flutter-apk/app-release.apk`

### Build App Bundle (untuk Google Play Store)

```bash
flutter build appbundle --release
```

### Build iOS

```bash
flutter build ios --release
```

## Struktur Project

```
lib/
├── main.dart                      # Entry point aplikasi
├── firebase_options.dart          # Konfigurasi Firebase
├── models/                        # Data models
│   ├── user_model.dart
│   ├── pond_model.dart
│   ├── feed_ingredient_model.dart
│   ├── feed_formula_model.dart
│   ├── feed_simulation_model.dart
│   └── growth_log_model.dart
├── services/                      # Business logic services
│   ├── auth_service.dart
│   ├── firestore_service.dart
│   ├── commodity_price_service.dart
│   └── feed_calculator_service.dart
├── providers/                     # State management
│   ├── auth_provider.dart
│   ├── pond_provider.dart
│   └── feed_provider.dart
├── screens/                       # UI screens
│   ├── splash_screen.dart
│   ├── login_screen.dart
│   ├── register_screen.dart
│   ├── dashboard_screen.dart
│   ├── pond_list_screen.dart
│   ├── pond_form_screen.dart
│   ├── pond_detail_screen.dart
│   ├── ingredient_list_screen.dart
│   ├── ingredient_form_screen.dart
│   ├── formula_list_screen.dart
│   ├── formula_form_screen.dart
│   ├── simulation_screen.dart
│   ├── growth_log_screen.dart
│   └── chart_screen.dart
└── widgets/                       # Reusable widgets
    ├── custom_text_field.dart
    ├── summary_card.dart
    └── empty_state.dart
```

## Cara Penggunaan

### 1. Registrasi dan Login
- Buka aplikasi
- Daftar dengan email dan password
- Login ke aplikasi

### 2. Tambah Data Kolam
- Klik menu "Data Kolam"
- Tambah kolam baru dengan informasi:
  - Nama kolam
  - Jenis ikan (Lele, Nila, Patin, dll)
  - Jumlah ikan
  - Umur ikan (hari)
  - Bobot rata-rata (gram)
  - Target panen
  - Harga jual perkiraan

### 3. Tambah Bahan Pakan
- Klik menu "Bahan Pakan"
- Tambah bahan pakan alternatif:
  - Nama bahan (Dedak, Ampas Tahu, Jagung, dll)
  - Kategori
  - Harga per kg (input real dari pasar lokal)
  - Sumber harga (manual/API/pasar)
  - Ketersediaan
  - Catatan nutrisi

### 4. Buat Formula Pakan
- Klik menu "Formula Pakan"
- Buat formula baru:
  - Nama formula
  - Pilih bahan dan tentukan persentase
  - Total persentase harus 100%
  - Sistem akan menghitung biaya per kg otomatis

### 5. Simulasi Biaya
- Buka detail kolam
- Klik "Simulasi Biaya Pakan"
- Pilih formula pakan
- Input harga pakan pabrik
- Sistem akan membandingkan biaya dan penghematan

### 6. Log Pertumbuhan
- Buka detail kolam
- Klik "Log Pertumbuhan"
- Catat data mingguan:
  - Tanggal
  - Bobot rata-rata ikan
  - Jumlah ikan hidup
  - Formula pakan digunakan
  - Total pakan yang diberikan
  - Catatan kondisi
- Sistem akan menghitung FCR otomatis

### 7. Lihat Grafik dan Rekomendasi
- Setelah ada minimal 2 log pertumbuhan
- Klik "Grafik Pertumbuhan"
- Lihat grafik bobot ikan dan FCR
- Baca rekomendasi otomatis dari sistem

## Integrasi API Harga Pangan (Opsional)

Untuk mengintegrasikan API harga pangan publik (Panel Harga Badan Pangan, PIHPS Bank Indonesia, dll):

1. Edit file `lib/services/commodity_price_service.dart`
2. Tambahkan endpoint API yang tersedia
3. Implementasikan parsing response
4. Tambahkan API key jika diperlukan

Saat ini, aplikasi menggunakan input manual dari pengguna untuk memastikan data tetap real dan tidak dummy.

## Troubleshooting

### Firebase initialization error
- Pastikan `google-services.json` (Android) atau `GoogleService-Info.plist` (iOS) sudah ditambahkan
- Jalankan `flutterfire configure` untuk regenerate konfigurasi

### Build error di Android
- Pastikan Android SDK dan Gradle terinstall dengan benar
- Jalankan `flutter clean` kemudian `flutter pub get`

### Firestore permission denied
- Pastikan Firestore Rules sudah dikonfigurasi dengan benar
- Pastikan user sudah login sebelum mengakses data

## Lisensi

MIT License - Bebas digunakan untuk tujuan pembelajaran dan komersial

## Kontak & Support

Untuk pertanyaan atau dukungan, silakan buat issue di repository ini.

---

**EcoFeed Planner** - Membantu pembudidaya ikan menghemat biaya pakan dengan memanfaatkan limbah pertanian secara efisien.
