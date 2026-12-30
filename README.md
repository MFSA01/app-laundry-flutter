# SmartLaundry

Aplikasi manajemen laundry berbasis Flutter dengan dua peran pengguna:
**Owner** dan **Staff**. Setiap peran mendapat dashboard yang berbeda setelah
login.

---

## Modul 14

Lihat [panduan pengguna, pengujian, dan deployment](modul-14.md).

## Modul 13

Lihat [hasil latihan, gambar aplikasi, dan panduan praktikum](modul-13.md).
Mulai dari [persiapan database dan API](smartlaundry_api/README.md). Login memerlukan server PHP dan MySQL yang aktif.

- AuthGate memeriksa sesi tersimpan sebelum membuka dashboard. Login memakai email dan kata sandi yang diverifikasi API.
- Owner dan Staff dapat mengelola pelanggan, membuat transaksi, dan menerima pembayaran.
- Owner dapat mengatur layanan, membuat dan menonaktifkan akun, serta melihat laporan keuangan.
- Kedua peran dapat mengubah profil dan kata sandi, memeriksa riwayat login, dan keluar dari satu atau semua perangkat.
- Angka contoh pada Beranda masih berasal dari modul UI. Untuk data pembayaran aktual, gunakan tab Keuangan milik Owner.

| Peran praktikum | Email | Kata sandi |
| --- | --- | --- |
| Owner | `owner@laundry.com` | `Owner123!` |
| Staff | `staff@laundry.com` | `Staff123!` |

Akun dibuat dengan `php smartlaundry_api/scripts/seed_users.php` untuk pengujian lokal. Huruf besar, huruf kecil, dan spasi pada kata sandi diperhitungkan.

## Pemetaan Warna Status

Diatur di `lib/widgets/status_badge.dart` (`StatusBadge.colorFor`):

| Status         | Warna     |
| -------------- | --------- |
| `Diterima`     | Biru muda |
| `Dicuci`       | Biru      |
| `Disetrika`    | Ungu      |
| `Siap Diambil` | Hijau     |
| `Selesai`      | Abu-abu   |

Status lain (tidak dikenal) memakai warna oranye sebagai fallback.

---

## Struktur Project

```
lib/
├── main.dart                        # Entry point (SmartLaundryApp)
├── models/
│   └── layanan.dart                 # Model Layanan + koleksi daftarLayanan
├── screens/
│   ├── welcome_screen.dart          # Layar sambutan
│   ├── login_screen_class.dart      # Form login REST API
│   ├── dashboard_screen.dart        # Shell bottom navigation per role
│   ├── staff_dashboard.dart         # Beranda Staff
│   ├── owner_dashboard.dart         # Beranda Owner
│   ├── profile_screen.dart          # Profil kedua peran
│   └── layanan_screen.dart          # Daftar layanan (ListView.builder)
├── theme/
│   └── app_theme.dart               # Warna & tema Material 3
└── widgets/
    ├── dashboard_header.dart        # Header "Halo, {nama}"
    ├── summary_card.dart            # Kartu ringkasan angka
    ├── transaction_card.dart        # Kartu transaksi
    ├── status_badge.dart            # Badge warna status transaksi
    ├── layanan_card.dart            # Kartu satu layanan
    └── customer_card.dart           # Kartu satu pelanggan

assets/
├── logo.png
├── laundry.png
├── owner.png
└── staff.png

test/
├── widget_test.dart                 # Login, sesi, hak akses dan logout
├── layanan_screen_test.dart         # Daftar layanan
├── customer_card_test.dart          # CustomerCard
└── status_badge_test.dart           # Warna status transaksi
```

---

## Teknologi

- **Flutter 3.47** (Material 3) / **Dart 3.13**
- Provider, HTTP, Flutter Secure Storage dan Local Auth
- Aset didaftarkan per folder melalui `pubspec.yaml` (`assets/`)

---

## Menjalankan Flutter setelah API aktif

```bash
# 1. Ambil dependency
flutter pub get

# 2. Jalankan aplikasi
flutter run

# Cek kualitas kode
flutter analyze

# Jalankan seluruh test
flutter test
```

Untuk build web:

```bash
flutter build web --release
```
