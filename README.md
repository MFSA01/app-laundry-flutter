# SmartLaundry

Aplikasi manajemen laundry berbasis Flutter dengan dua peran pengguna:
**Owner** dan **Staff**. Setiap peran mendapat dashboard yang berbeda setelah
login.

---

## Fitur

- **Onboarding** — layar sambutan (`WelcomeScreen`) dengan tombol masuk.
- **Login berbasis role** — satu form login, diarahkan ke dashboard sesuai peran.
- **Dashboard Staff** — ringkasan order masuk & siap diambil, daftar deadline
  hari ini, dan tombol transaksi baru.
- **Dashboard Owner** — ringkasan pemasukan, pengeluaran, laba bersih, dan
  transaksi aktif.
- **Profil akun** — informasi akun, pengaturan notifikasi, ubah kata sandi,
  bantuan, serta keluar akun dengan dialog konfirmasi.
- **Daftar layanan** — harga cuci setrika, cuci kering, setrika saja, dan
  bedcover, dibangun dengan `ListView.builder`.
- **Status transaksi berwarna** — badge otomatis berubah warna sesuai status.
- **Navigasi bawah** — Beranda, Transaksi, Stok, dan Profil/Keuangan.

---

## Akun Demo

Kredensial masih **hardcoded** di
`lib/screens/login_screen_class.dart` pada map `_accounts`.

| Email             | Kata Sandi | Role  |
| ----------------- | ---------- | ----- |
| `stevi@gmail.com` | `12345`    | Owner |
| `siti@gmail.com`  | `12345`    | Staff |

> Email dan kata sandi tidak membedakan huruf besar/kecil karena di-`trim()` dan
> di-`toLowerCase()` sebelum dicek.

### Alur navigasi

```
WelcomeScreen → LoginScreen → DashboardScreen(role)
                                   ├── Beranda   → OwnerDashboard / StaffDashboard
                                   ├── Transaksi → placeholder
                                   ├── Stok      → placeholder
                                   └── Keuangan / Profil → ProfileScreen (Staff)
```

---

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
│   ├── login_screen_class.dart      # Form login + cek kredensial
│   ├── dashboard_screen.dart        # Shell bottom navigation per role
│   ├── staff_dashboard.dart         # Beranda Staff
│   ├── owner_dashboard.dart         # Beranda Owner
│   ├── profile_screen.dart          # Profil akun Staff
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
├── widget_test.dart                 # Alur welcome, login, dashboard, profil
├── layanan_screen_test.dart         # Daftar layanan
├── customer_card_test.dart          # CustomerCard
└── status_badge_test.dart           # Warna status transaksi
```

---

## Teknologi

- **Flutter 3.47** (Material 3) / **Dart 3.13**
- Tanpa dependency eksternal selain `cupertino_icons`
- Aset didaftarkan per folder melalui `pubspec.yaml` (`assets/`)

---

## Cara Menjalankan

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

---

## Status & Keterbatasan

Project ini masih berupa prototipe UI, sehingga:

- **Login dan data masih hardcoded** — belum ada backend, database, atau API.
- **Tab Transaksi dan Stok** masih berupa placeholder.
- **`LayananScreen` belum terhubung** ke bottom navigation; saat ini harus
  dibuka manual, misalnya:
  ```dart
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => const LayananScreen()),
  );
  ```
- **`CustomerCard`** sudah tersedia sebagai widget reusable, tetapi belum
  dipakai di layar mana pun.
- Data profil (nama, WhatsApp, cabang, email) pada `ProfileScreen` masih statis.

Langkah lanjutan yang disarankan: integrasi backend/auth sungguhan, halaman
transaksi, manajemen stok, dan daftar pelanggan yang memakai `CustomerCard`.
