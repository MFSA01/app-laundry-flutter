# SmartLaundry API (Modul 13)

REST API PHP + PDO + MySQL untuk aplikasi SmartLaundry. Data pelanggan, layanan, transaksi, detail transaksi, dan pembayaran kini tersimpan permanen di database `smart_laundry`.

## 1. Persiapan Database

Gunakan PHP 8.1+ dengan `pdo_mysql` dan `mbstring`. Jalankan MySQL terlebih dahulu. Contoh PowerShell dari root proyek dengan MySQL di PATH atau terminal Laragon.

```powershell
Set-Location smartlaundry_api
Get-Content database/schema.sql | mysql -h 127.0.0.1 -u root
# Hanya untuk instalasi baru. Simpan sandi acak yang ditampilkan MySQL.
Get-Content database/create_user.sql | mysql -h 127.0.0.1 -u root
$env:DB_PASS = Read-Host 'Sandi akun database aplikasi'
php scripts/seed_users.php
```

Jika akun database Modul 12 sudah tersedia, lewati `create_user.sql`. Tambahkan `-p` untuk akun root bersandi. Di luar terminal Laragon, gunakan jalur `mysql.exe` yang sesuai dengan instalasi lokal.

Skema menambahkan `users`, `user_tokens`, `login_history`, dan `transaksi_pembuat` pada lima tabel Modul 12. Skema juga mengisi master pelanggan dan layanan contoh yang belum ada. Data transaksi lama tetap dipertahankan. Untuk menambahkan tabel saja, jalankan blok SQL dari komentar `-- Modul 13.` hingga sebelum `-- Master data awal` di database `smart_laundry`.

Skrip seed khusus CLI membuat dua [akun praktikum](../modul-13.md) tanpa mengganti password akun yang sudah ada.

Koneksi database ada di `config/database.php` dan dapat disesuaikan lewat environment variable `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, dan `DB_PASS`. Default-nya:

```text
host     : 127.0.0.1
port     : 3306
database : smart_laundry
user     : smartlaundry_app
password : diatur melalui DB_PASS
```

## 2. Menjalankan Server

Dari folder `smartlaundry_api`:

```bash
php -S 127.0.0.1:8000 router.php
```

Atau dari root project:

```bash
php -S 127.0.0.1:8000 -t smartlaundry_api smartlaundry_api/router.php
```

Base URL lokal: `http://localhost:8000`.

## 3. Endpoint

Gunakan router di atas agar direktori SQL, skrip, dan konfigurasi tidak disajikan. Semua endpoint aplikasi selain login memerlukan header `Authorization: Bearer <token>`. Kirim body sebagai JSON. Server mengembalikan 401 untuk sesi yang tidak valid dan 403 untuk hak akses yang tidak sesuai.

| Metode | Endpoint | Penggunaan |
| --- | --- | --- |
| POST | `/auth/login.php` | Kirim `email` dan `password`, simpan `data.token` |
| GET | `/auth/me.php` | Profil dan sisa masa berlaku dalam detik |
| PUT | `/auth/me.php` | Perbarui `nama`, `telepon`, `cabang` |
| POST | `/auth/logout.php` | Cabut token sekarang, atau kirim `{"all":true}` untuk semua perangkat |
| POST | `/auth/password.php` | Kirim `current_password` dan `new_password`, semua sesi dicabut |
| GET | `/auth/history.php` | 20 upaya login pribadi terakhir |
| GET | `/katalog.php` | Tarif aktif untuk transaksi kedua peran |
| GET, POST, PUT | `/users.php` | Owner melihat, membuat, mengaktifkan atau menonaktifkan akun |
| GET | `/laporan/keuangan.php` | Owner melihat tagihan, pemasukan dan piutang |

Seluruh metode `/layanan.php` khusus Owner. Pelanggan, transaksi, dan pembayaran tersedia bagi kedua peran. Setiap respons menggunakan format JSON berikut.

```json
{
  "success": true,
  "message": "Pesan",
  "data": {}
}
```

| Method | Endpoint | Fungsi |
| :--- | :--- | :--- |
| `GET` | `/pelanggan.php` | Daftar pelanggan (urut nama) |
| `GET` | `/pelanggan.php?id=P001` | Detail pelanggan |
| `POST` | `/pelanggan.php` | Tambah pelanggan |
| `PUT` | `/pelanggan.php?id=P001` | Edit pelanggan |
| `DELETE` | `/pelanggan.php?id=P001` | Hapus pelanggan (ditolak untuk `UMUM` atau yang masih punya transaksi) |
| `GET` | `/layanan.php` | Daftar layanan aktif |
| `POST` | `/layanan.php` | Tambah layanan |
| `PUT` | `/layanan.php?id=L001` | Edit layanan |
| `DELETE` | `/layanan.php?id=L001` | Nonaktifkan layanan (soft delete, `aktif = 0`) |
| `GET` | `/transaksi.php` | Riwayat transaksi terbaru beserta status pembayaran |
| `GET` | `/transaksi.php?id=1` | Detail transaksi, item, dan pembayaran |
| `POST` | `/transaksi.php` | Simpan transaksi multi-item (server menghitung ulang harga, subtotal, diskon, total) |
| `POST` | `/pembayaran.php` | Pembayaran tambahan/pelunasan |

### Validasi penting

- Pelanggan: nama 3–100 karakter, nomor WhatsApp unik 10–15 digit, `UMUM` tidak dapat diubah/dihapus.
- Layanan: nama wajib, satuan `kg`/`pcs`, harga reguler dan express > 0.
- Transaksi:
  - `request_id` wajib dan unik (mencegah transaksi tersimpan ganda).
  - `estimasi_selesai` format `YYYY-MM-DD HH:mm:ss` dan harus di masa depan.
  - Berat `kg` harus kelipatan 0,5; jumlah `pcs` harus bilangan bulat.
  - Harga pada item harus sama dengan tarif aktif di database; jika berubah, server membalas `409`.
  - Jenis pembayaran: `Lunas` (nominal = total), `DP` (0 < nominal < total), `Bayar Nanti` (nominal 0 dan total > 0).
  - Metode pembayaran `Tunai`, `Transfer`, atau `QRIS` wajib diisi jika nominal > 0.
  - Disimpan dalam satu transaksi database (`beginTransaction`, `commit`, `rollBack`).
- Pembayaran tambahan: nominal > 0, tidak boleh melebihi sisa tagihan; status berubah menjadi `DP` atau `Lunas`.

Contoh payload `POST /transaksi.php`:

```json
{
  "request_id": "smartlaundry-demo-001",
  "pelanggan_id": "P001",
  "estimasi_selesai": "2030-01-01 17:00:00",
  "catatan": "Pisahkan pakaian putih",
  "diskon": 3000,
  "items": [
    {
      "layanan_id": "L001",
      "durasi": "Reguler",
      "jumlah": 3.5,
      "harga": 8000,
      "catatan": "Pakaian putih"
    },
    {
      "layanan_id": "L003",
      "durasi": "Reguler",
      "jumlah": 3,
      "harga": 5000,
      "catatan": null
    }
  ],
  "pembayaran": {
    "jenis": "DP",
    "metode": "Tunai",
    "nominal": 20000
  }
}
```

## 4. Postman Collection

Jalankan [koleksi Modul 13](postman/SmartLaundry_Modul13.postman_collection.json) secara berurutan di Collection Runner dengan akun seed lokal. Login menyetel token sementara untuk request berikutnya, lalu logout mencabutnya. Gunakan database praktikum.

Untuk mengulang pengujian Modul 12, isi variabel `owner_token` pada koleksi berikut dengan token Owner yang masih aktif. Jangan mengekspor atau menyimpan token ke Git.

```text
smartlaundry_api/postman/SmartLaundry_Modul12.postman_collection.json
```

Koleksi berisi folder Pelanggan, Layanan, Transaksi, dan Pembayaran beserta test script. Jalankan seluruh collection/folder secara berurutan agar variable `pelanggan_id`, `layanan_id`, `transaksi_id`, dan `transaksi_invoice` terisi otomatis.

Catatan:

- Request tambah pelanggan membuat nomor WhatsApp unik dari timestamp sehingga aman dijalankan ulang.
- Transaction request ID dibuat unik dengan `{{$guid}}`; request duplikat diuji untuk memastikan server membalas `409`.
- Koleksi membuat satu transaksi demo. Tidak ada endpoint hapus transaksi, jadi bersihkan manual jika perlu dari database pengembangan.

## 5. Skrip SQL Latihan

- Latihan 1 (CRUD pelanggan): `database/latihan_1_pelanggan.sql`
  ```bash
  mysql -h 127.0.0.1 -u root smart_laundry < database/latihan_1_pelanggan.sql
  ```
- Latihan 3 (laporan transaksi): `database/latihan_3_laporan.sql`
  ```bash
  mysql -h 127.0.0.1 -u root smart_laundry < database/latihan_3_laporan.sql
  ```

Keduanya aman untuk data master; Latihan 1 menghapus kembali pelanggan latihan `LATIHAN-01` di akhir skrip.

## 6. Menjalankan Flutter

- Android Emulator: default `ApiConfig` memakai `http://10.0.2.2:8000`.
- Web/desktop/iOS simulator: memakai `http://localhost:8000`.
- Override base URL:
  ```bash
  flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000
  ```

Alamat endpoint diatur di `lib/config/api_config.dart`: `pelanggan`, `layanan`, `transaksi`, dan `pembayaran`.

Verifikasi proyek:

```bash
flutter analyze
flutter test
```
