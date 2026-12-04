# KostCare

Aplikasi pemesanan layanan kebersihan kos berbasis Flutter (frontend) dan Laravel + Sanctum (backend).

## Deskripsi

KostCare adalah solusi lengkap untuk manajemen layanan kebersihan kos, memunginkan penghunis kos dan pelanggan untuk dengan mudah jadwalkan dan mengatur jasa pemeliharan kos. Aplikasi ini memungkinkan pemesanan layanan cleaning, pengelolaan data kos, dan tracking status pemesanan dalam waktu nyata.

## Tech Stack

- **Frontend**: Flutter, Dart
- **Backend**: Laravel, PHP 8.3, Sanctum (API Authentication)
- **Database**: MySQL
- **Tools**: Composer, PHP, VS Code / Android Studio

## Struktur Repo

```
KostCare/
├── backend/          - Proyek Laravel
├── frontend/         - Proyek Flutter
├── docs/
│   ├── mockup/       - Mockup desain antarmuka
│   ├── ERD/          - Entity Relationship Diagram
│   └── dokumentasi/  - Dokumentasi lengkap
├── .gitignore        - File ignorasi Git
└── README.md         - Dokumentasi proyek
```

## Fitur

- **Autentikasi**: Login/register dengan Laravel Sanctum (token-based auth)
- **Manajemen Kos**: Daftar dan kelola data kos
- **Pemesanan Layanan**: Sistem pemesanan jasa cleaning dengan status tracking
- **Jadwal Pemeliharaan**: Jadwalkan kebersihan rutin
- **Dashboard**: Antarmuka terpisah untuk penghuni dan admin
- **Notifikasi**: Notifikasi status pemesanan
- **Responsive UI**: Antarmuka yang responsif di berbagai device

## Getting Started

### Backend (Laravel)

```bash
cd backend
composer install
cp .env.example .env
php artisan key:generate
php artisan migrate
php artisan serve
```

### Frontend (Flutter)

```bash
cd frontend
flutter pub get
flutter run
```