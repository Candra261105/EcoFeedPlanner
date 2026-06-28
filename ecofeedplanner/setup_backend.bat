@echo off
echo ========================================
echo   EcoFeed Planner - Backend Setup
echo ========================================
echo.

cd /d C:\laragon\www\ecofeed-api

echo [1/6] Installing Laravel Sanctum...
call composer require laravel/sanctum

echo.
echo [2/6] Publishing Sanctum...
call php artisan vendor:publish --provider="Laravel\Sanctum\SanctumServiceProvider"

echo.
echo [3/6] Creating database...
echo CREATE DATABASE IF NOT EXISTS ecofeed_planner CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci; | "C:\laragon\bin\mysql\mysql-8.0.30-winx64\bin\mysql.exe" -u root

echo.
echo [4/6] Running migrations...
call php artisan migrate

echo.
echo [5/6] Clearing cache...
call php artisan config:clear
call php artisan cache:clear

echo.
echo [6/6] Starting Laravel server...
echo Backend will run at: http://127.0.0.1:8000
echo Press Ctrl+C to stop the server
echo.
call php artisan serve

pause
