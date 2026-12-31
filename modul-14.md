# Modul 14 ? SmartLaundry

## Latihan dan tugas

| Level | Implementasi |
| --- | --- |
| Final Integration | Login Owner/Staff, pelanggan, katalog, item, diskon, pembayaran, dan detail transaksi terhubung melalui PHP/PDO dan MySQL. |
| Complete Business Process | DP, Lunas, Bayar Nanti, pelunasan, transisi status, dan nota dari data transaksi aktual. |
| Quality Assurance | 10 unit test kalkulator, widget test, skenario integrasi login, dan pengujian API. |
| Code Management | Branch `main` dan `feature/modul-14`, dokumentasi, dan password database melalui environment. |
| Release and Deployment | Build release Android untuk demonstrasi lokal melalui ADB. |

Bonus yang dikerjakan mencakup cetak nota PDF dan riwayat perubahan status.

## Panduan pengguna

1. Masuk menggunakan akun praktikum dari [Modul 13](modul-13.md).
2. Pilih **Transaksi Baru**, pelanggan, layanan, kuantitas dan estimasi. Ubah atau hapus item sebelum melanjutkan.
3. Masukkan diskon, pilih DP, Lunas, atau Bayar Nanti, lalu simpan.
4. Buka **Transaksi** dan ketuk kartu invoice. Detail memuat tagihan, pembayaran, nota dan riwayat status.
5. Pilih **Bayar Sisa** untuk pelunasan. Pilih **Ubah status laundry** untuk melanjutkan proses. Alur umum adalah Diterima ? Dicuci ? Disetrika ? Siap Diambil ? Selesai. Layanan tanpa setrika dapat langsung siap diambil setelah Dicuci.
6. Pilih **Cetak Nota PDF** untuk membuka dialog cetak sistem.

## Database dan API

Impor [schema.sql](smartlaundry_api/database/schema.sql) ke MySQL praktikum. Tabel tambahan `riwayat_status` memiliki FK ke `transaksi` dan `users`. Satu transaksi memiliki banyak detail layanan, pembayaran, dan perubahan status. Status aktif tersimpan di `transaksi`, sedangkan perubahan dan ID petugas dicatat bersama dalam satu transaksi database. Transaksi historis tetap dapat dibuka meski riwayatnya kosong.

```mermaid
erDiagram
    PELANGGAN ||--o{ TRANSAKSI : memesan
    TRANSAKSI ||--|{ TRANSAKSI_DETAIL : berisi
    LAYANAN ||--o{ TRANSAKSI_DETAIL : dipilih
    TRANSAKSI ||--o{ PEMBAYARAN : dibayar
    TRANSAKSI ||--o{ RIWAYAT_STATUS : berubah
    USERS ||--o{ RIWAYAT_STATUS : mencatat
```

- `GET /transaksi.php?id=123` menghasilkan detail, item, pembayaran, dan `riwayat_status`.
- `PUT /transaksi.php?id=123` menerima JSON `{"status_laundry":"Dicuci"}`. Owner dan Staff memakai token sesi. Server mengembalikan HTTP 409 bila transisi tidak sah.
- Endpoint lainnya mengikuti [dokumentasi API](smartlaundry_api/README.md).

## Menjalankan dan menguji

Gunakan server praktikum dengan akun database yang sesuai. Pada PowerShell dari root proyek, jalankan server setelah [menyiapkan skema dan akun database](smartlaundry_api/README.md).

```powershell
$env:DB_PASS = Read-Host 'Sandi akun database aplikasi'
php smartlaundry_api/scripts/seed_users.php
php -S 127.0.0.1:18014 -t smartlaundry_api smartlaundry_api/router.php
```

```powershell
flutter analyze
flutter test
$env:SMARTLAUNDRY_TEST_API = 'http://127.0.0.1:18014'
$env:SMARTLAUNDRY_TEST_PASSWORD = Read-Host 'Sandi Staff praktikum'
python tool/test_modul14_api.py
adb reverse tcp:18014 tcp:18014
flutter test integration_test/app_test.dart -d <id-perangkat> --dart-define=API_BASE_URL=http://127.0.0.1:18014
flutter build apk --release --dart-define=API_BASE_URL=http://127.0.0.1:18014
adb install -r build/app/outputs/flutter-apk/app-release.apk
# APK debug untuk demonstrasi, bila diperlukan
flutter build apk --debug --dart-define=API_BASE_URL=http://127.0.0.1:18014
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

Widget test yang sudah ada menguji [StatusBadge](test/status_badge_test.dart), [penambahan item](test/modul10_test.dart), dan [login kosong](test/widget_test.dart). Skrip API membuat tiga transaksi di database pengujian. UAT pengguna mengikuti panduan di atas, termasuk memeriksa nominal dan tampilan nota.

APK praktikum memakai signing debug yang sudah dikonfigurasi di proyek dan mengakses localhost perangkat melalui `adb reverse`. Untuk distribusi publik, gunakan backend HTTPS yang dapat diakses perangkat dan signing produksi.

## Hasil pengujian otomatis

- `flutter analyze --no-pub` selesai tanpa temuan.
- Suite Flutter lulus 70 tes. Sepuluh tes kalkulator mencakup seluruh skenario Modul 14.
- Integration test dengan Flutter Tester dan REST API nyata lulus untuk login Owner, pemilihan dashboard, serta logout. Penyimpanan token menggunakan adapter dalam memori pada pengujian ini.
- Pengujian API dengan PHP dan MySQL terpisah lulus untuk DP, Lunas, Bayar Nanti, pelunasan, validasi transisi status, riwayat, serta pencabutan sesi.

- APK release universal sekitar 55 MB berhasil dibangun, diverifikasi tanda tangannya, dan dipasang di emulator Android 7.0. Sesi Owner tersimpan berhasil divalidasi lagi saat APK release dibuka.
- APK debug terpasang pada emulator Android 7.0. Login Owner, riwayat, detail, perubahan status dan pratinjau cetak PDF berhasil diperiksa setelah instalasi.

| Dashboard Owner | Detail nota | Pratinjau cetak |
| --- | --- | --- |
| <img src="docs/modul14/dashboard.png" width="240" alt="Dashboard Owner setelah login"> | <img src="docs/modul14/nota.png" width="240" alt="Detail nota transaksi pada emulator"> | <img src="docs/modul14/print.png" width="240" alt="Pratinjau cetak nota Android"> |

## Jawaban evaluasi

- Pilihan ganda 1?10: **B, D, A, C, B, D, A, C, B, D**.
- Benar/salah 1?5: **Salah, Benar, Benar, Salah, Benar**.
- Jawaban singkat 1?5: `flutter analyze`, `expect()`, `git push`, `finally`, **Rp50.000**.

### Diskusi

1. Arsitektur memisahkan perubahan UI, aturan bisnis dan akses data sehingga tiap bagian lebih mudah dirawat dan diuji.
2. Unit test memeriksa fungsi atau kelas, widget test memeriksa tampilan dan interaksi, integration test menjalankan alur antarkomponen.
3. Aturan bisnis di luar UI dapat dipakai kembali dan diuji tanpa merender halaman.
4. Backend memegang tarif dan data pembayaran serta menghitung ulang total agar transaksi konsisten.
5. Database transaction menyimpan header, detail dan pembayaran sebagai satu kesatuan. Kegagalan salah satu langkah memicu rollback.
6. Riwayat terpisah mendukung beberapa pembayaran, waktu dan metode berbeda, serta audit pelunasan.
7. Testing membandingkan hasil aktual dengan harapan. Debugging menelusuri penyebab kegagalan lalu memperbaikinya.
8. Git mencatat perubahan, mendukung kolaborasi melalui branch, dan membantu menelusuri regresi.
9. Debug mendukung inspeksi dan hot reload. Profile dipakai mengukur performa. Release dioptimalkan untuk distribusi.
10. Siapkan API dan database, konfigurasi endpoint, pengujian, signing, APK, dokumentasi, dan uji instalasi.
