# EcoFeed Planner (Flutter)

Aplikasi klien EcoFeed Planner. Lihat [README utama](../README.md) untuk fitur, screenshot, satuan, dan batasan.

## Menjalankan

```bash
flutter pub get
flutter run -d chrome --web-port=8080 --dart-define=ALAMAT_API=http://127.0.0.1:8000/api
```

Untuk Android Emulator:

```bash
flutter run --dart-define=ALAMAT_API=http://10.0.2.2:8000/api
```

Alamat API diatur lewat `--dart-define=ALAMAT_API=...` (default `http://127.0.0.1:8000/api`).

## Pengujian

```bash
flutter analyze --no-fatal-infos
flutter test
```

Autentikasi memakai API Laravel Sanctum. Data kolam, bahan, simulasi, dan log pertumbuhan saat ini disimpan lokal di perangkat melalui `SharedPreferences`.
