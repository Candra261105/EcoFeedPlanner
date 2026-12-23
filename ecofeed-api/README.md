# EcoFeed Planner API

REST API Laravel untuk EcoFeed Planner (autentikasi Sanctum dan CRUD data budidaya). Dokumentasi lengkap, screenshot, serta batasan aplikasi ada di [README utama](../README.md).

## Kebutuhan

- PHP 8.3+ dengan ekstensi `mbstring`, `pdo_sqlite`/`pdo_mysql`, `xml`, `curl`, `zip`
- Composer 2

## Menjalankan

```bash
composer install
cp .env.example .env
php artisan key:generate
touch database/database.sqlite   # lewati jika memakai MySQL
php artisan migrate --seed
php artisan serve --host=127.0.0.1 --port=8000
```

Jika memakai MySQL, ubah `DB_CONNECTION=mysql` beserta kredensialnya di `.env`. Atur `CORS_ALLOWED_ORIGINS` sesuai origin aplikasi web (default `http://localhost:8080,http://127.0.0.1:8080`).

Seeder pengembangan membuat akun `demo@ecofeed.test` / `password123` beserta data dummy.

## Endpoint utama

- `POST /api/register`, `POST /api/login` (rate limit 10/menit)
- `GET /api/user`, `POST /api/logout` (Bearer token Sanctum)
- `apiResource /api/ponds`
- `apiResource /api/feed-ingredients`
- `GET|POST|DELETE /api/feed-formulas`
- `GET|POST /api/feed-simulations`
- `GET /api/ponds/{pond}/growth-logs`, `POST /api/growth-logs`, `DELETE /api/growth-logs/{growthLog}`

Semua endpoint dalam grup `auth:sanctum` memakai rate limit 120/menit dan memeriksa kepemilikan data per pengguna.

## Pengujian

```bash
php artisan test
./vendor/bin/pint --test
```
