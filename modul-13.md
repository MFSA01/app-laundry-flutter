# Modul 13 • Autentikasi, otorisasi, dan keamanan SmartLaundry

Implementasi melanjutkan aplikasi Flutter, Provider, PHP PDO, dan MySQL Modul 12. Tiga latihan pada halaman 60–61 membentuk lima level tugas pada halaman 62.

## Menjalankan praktikum

1. Nyalakan MySQL di Laragon. Dari folder `smart_laundry`, jalankan perintah di bawah melalui PowerShell. Contoh memakai lokasi MySQL pada komputer pengembangan dan akun database aplikasi dari Modul 12.
2. Untuk instalasi baru, ikuti [persiapan akun database](smartlaundry_api/README.md) setelah mengimpor skema dan sebelum menjalankan seed.
3. Biarkan terminal server terbuka. Jalankan Flutter dari terminal kedua.

```powershell
$mysql = 'D:\laragon\bin\mysql\mysql-8.4.3-winx64\bin\mysql.exe'
Get-Content smartlaundry_api/database/schema.sql | & $mysql -h 127.0.0.1 -u root
$env:DB_PASS = Read-Host 'Sandi akun database aplikasi'
php smartlaundry_api/scripts/seed_users.php
php -S 127.0.0.1:8000 -t smartlaundry_api smartlaundry_api/router.php
```

```powershell
flutter pub get
flutter run -d chrome --web-port=5200 --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

Untuk emulator Android, gunakan `flutter run` dan pilih emulator. Alamat API bawaannya `http://10.0.2.2:8000`. HTTP lokal ditujukan untuk pengembangan. Di Windows, bila Flutter meminta izin pembuatan symlink, aktifkan Developer Mode untuk menjalankan `flutter pub get` pada salinan baru.

| Akun praktikum | Email | Kata sandi awal |
| --- | --- | --- |
| Owner | `owner@laundry.com` | `Owner123!` |
| Staff | `staff@laundry.com` | `Staff123!` |

Seed dapat diulang tanpa mengubah kata sandi akun yang sudah ada. Jangan gunakan akun contoh di produksi. Atur kredensial database melalui variabel lingkungan dan gunakan HTTPS di server publik.

## Latihan 1 • Login dengan MySQL

[Skema](smartlaundry_api/database/schema.sql) menyediakan tabel `users`. [Seed CLI](smartlaundry_api/scripts/seed_users.php) menyimpan hasil `password_hash()`. [API login](smartlaundry_api/auth/login.php) memeriksa email, status aktif, dan kata sandi dengan `password_verify()`. [Form login](lib/screens/login_screen_class.dart) memvalidasi isian, menunjukkan indikator proses, mencegah pengiriman berulang, serta menampilkan pesan ketika API menolak login.

| Kasus | Hasil |
| --- | --- |
| Email atau kata sandi kosong | Form meminta pengguna melengkapi isian |
| Kredensial salah atau akun nonaktif | HTTP 401 dan pesan umum |
| Kredensial benar | HTTP 200, profil pengguna, peran, token Bearer dan masa berlaku 86.400 detik |
| Lima kegagalan pada pasangan email dan IP dalam lima menit | Permintaan berikutnya mendapat HTTP 429 selama batas masih tercapai |

## Latihan 2 • Pengelolaan sesi

[AuthService](lib/services/auth_service.dart) menghubungkan Flutter dengan API. [AuthProvider](lib/providers/auth_provider.dart) mengelola status, [StorageService](lib/services/storage_service.dart) menyimpan token melalui Flutter Secure Storage, dan [AuthGate](lib/screens/auth_gate.dart) memilih layar login atau dashboard.

- Server membuat token dari 32 byte acak. Tabel `user_tokens` hanya menyimpan hash SHA-256 token beserta waktu kedaluwarsa UTC.
- Saat dibuka kembali, aplikasi memanggil [GET /auth/me.php](smartlaundry_api/auth/me.php). Timer mengikuti sisa masa berlaku dari server. Apabila jaringan terputus, token dipertahankan untuk validasi ulang dan dashboard tetap terkunci.
- [ApiService](lib/services/api_service.dart) mengirim Bearer Token. HTTP 401 menutup seluruh halaman sesi dan menghapus token. HTTP 403 mempertahankan sesi.
- Setelah konfirmasi di Profil, [POST /auth/logout.php](smartlaundry_api/auth/logout.php) mencabut token. Data sementara pelanggan, layanan, dan transaksi dilepas bersama navigator sesi. Jika server tidak dapat dihubungi, aplikasi memberi tahu pengguna bahwa logout belum berhasil.

| Login | Konfirmasi logout |
| --- | --- |
| <img src="docs/modul13/login.png" width="270" alt="Form login SmartLaundry"> | <img src="docs/modul13/logout.png" width="270" alt="Konfirmasi keluar dari akun"> |

## Latihan 3 • Hak akses Owner dan Staff

[Dashboard](lib/screens/dashboard_screen.dart) menampilkan menu berdasarkan peran yang diterima dari server. [Middleware PHP](smartlaundry_api/helpers/auth.php) memeriksa pengguna aktif, token, masa berlaku, dan hak akses setiap permintaan.

| Fitur | Owner | Staff | Endpoint |
| --- | --- | --- | --- |
| Dashboard dan profil | Ya | Ya | `auth/me.php` |
| Pelanggan | Ya | Ya | `pelanggan.php` |
| Transaksi dan tarif aktif | Ya | Ya | `transaksi.php`, `katalog.php` |
| Pembayaran dan pelunasan | Ya | Ya | `pembayaran.php` |
| Laporan keuangan | Ya | Tidak | `laporan/keuangan.php` |
| Master layanan | Ya | Tidak | `layanan.php` |
| Manajemen pengguna | Ya | Tidak | `users.php` |

Staff memilih tarif aktif melalui katalog saat membuat transaksi. Server menghitung ulang harga. Tab Keuangan Owner menghitung tagihan, pembayaran diterima, dan piutang dari MySQL. Ringkasan Beranda dari modul sebelumnya masih memakai data contoh.

| Menu Master milik Owner | Menu Master milik Staff |
| --- | --- |
| <img src="docs/modul13/owner.png" width="270" alt="Menu Owner dengan layanan, pengguna, dan keuangan"> | <img src="docs/modul13/staff.png" width="270" alt="Menu Staff dengan pelanggan"> |

Gambar di atas dihasilkan dari widget Flutter dengan respons API simulasi. Pengujian backend dilakukan terpisah menggunakan PHP dan MySQL.

## Tugas Minggu 13

| Level | Bukti implementasi |
| --- | --- |
| 1. Database Authentication | Tabel pengguna, dua akun, password hashing, dan login pada Latihan 1 |
| 2. Token Authentication | Pembuatan token di login dan verifikasi di middleware pada Latihan 2 |
| 3. Flutter Authentication | AuthService, AuthProvider, Secure Storage, form login, dan AuthGate |
| 4. Role-Based Access Control | Pembatasan menu dan endpoint pada Latihan 3 |
| 5. Session Security | Auto login, kedaluwarsa, penanganan 401, logout, dan pembersihan data sesi |

### Bonus Challenge

- Owner membuka **Master → Manajemen Pengguna** untuk membuat akun serta mengaktifkan atau menonaktifkannya. Menonaktifkan akun mencabut semua token pengguna tersebut.
- **Profil** menyediakan ganti kata sandi, logout semua perangkat, dan riwayat 20 percobaan login terakhir. Ganti kata sandi memerlukan kata sandi lama dan mencabut seluruh sesi.
- Jika perangkat mendukung dan memiliki biometrik terdaftar, pengguna dapat mengaktifkan verifikasi biometrik di Profil. Verifikasi dilakukan saat membuka kembali sesi tersimpan sebelum validasi token ke server. Pengujian otomatis menggunakan simulasi biometrik.
- API membatasi percobaan login. Pembuatan transaksi menyimpan ID pengguna terautentikasi di `transaksi_pembuat` dan mengembalikannya sebagai `created_by`. Transaksi lama dapat memiliki nilai kosong.

## Mengulangi pengujian

```powershell
flutter analyze
flutter test --coverage
npx newman run smartlaundry_api/postman/SmartLaundry_Modul13.postman_collection.json
```

[Pengujian Flutter](test/widget_test.dart) mencakup login, sesi, pembatasan menu, koneksi gagal, dan pembersihan halaman bertumpuk. [Koleksi Postman](smartlaundry_api/postman/SmartLaundry_Modul13.postman_collection.json) dapat dijalankan lewat Collection Runner dengan server lokal aktif dan akun seed. Koleksi memeriksa 21 request dengan 23 asersi, termasuk penolakan akses langsung Staff serta penggunaan ulang token sesudah logout.

### Hasil verifikasi lokal

| Pemeriksaan | Hasil |
| --- | --- |
| Analisis Flutter | Tidak ada masalah |
| Tes Flutter Modul 9–13 dan komponen | 60 lulus |
| Build aplikasi | Android debug dan web release berhasil dibuat |
| Sintaks PHP | 17 berkas lulus |
| Newman terhadap PHP dan MySQL | 23 asersi lulus, 0 gagal |
| Uji integrasi pada MySQL terpisah | Staff berhasil membuat transaksi Rp8.000 dan melunasinya. Laporan Owner mencatat pembayaran dan sisa piutang Rp0. |
| Uji pencabutan akses | Server menolak token kedaluwarsa, token akun nonaktif, serta token yang dicabut saat logout atau ganti kata sandi. |

Pengujian integrasi menggunakan database terpisah dari database Laragon yang biasa dipakai. Impor skema dan jalankan seed pada database praktikum sebelum demonstrasi.

Untuk pengumpulan, gunakan tautan repositori kelompok setelah perubahan lokal ini diunggah.
