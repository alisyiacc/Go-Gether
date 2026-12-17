# GOGether

Aplikasi komunitas Go (Group Order) untuk menghubungkan seller dan pembeli merch luar negeri.

## Struktur Proyek

| Bagian | Teknologi | Lokasi |
|---|---|---|
| Frontend | Flutter (Web/Mobile) | `lib/`, `android/`, `ios/`, `assets/` |
| Backend | Laravel (PHP) | `backend/` |
| API | REST API (Laravel Sanctum) | `backend/routes/api.php`, dokumentasi di `API.md` |
| Script Database | MySQL | `backend/database/gogether.sql` |

## Cara Menjalankan

### 1. Database
1. Buat database MySQL bernama `gogether`.
2. Impor `backend/database/gogether.sql`.

### 2. Backend
```
cd backend
composer install
copy .env.example .env
php artisan key:generate
php artisan serve
```
Atur koneksi database di `backend/.env` (`DB_DATABASE=gogether`, dst).
Server berjalan di `http://127.0.0.1:8000`.

### 3. Frontend
```
flutter pub get
flutter run -d chrome --web-port 5000
```

## Dokumentasi API
Lihat [API.md](API.md).