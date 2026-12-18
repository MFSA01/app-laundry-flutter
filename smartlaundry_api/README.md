# SmartLaundry API (Modul 12)

REST API PHP + PDO + MySQL untuk aplikasi SmartLaundry. Data pelanggan, layanan, transaksi, detail transaksi, dan pembayaran kini tersimpan permanen di database `smart_laundry`.

## 1. Persiapan Database

Jalankan dari terminal yang memiliki akses ke MySQL (Laragon/XAMPP/CLI):

```bash
cd smartlaundry_api
mysql -h 127.0.0.1 -u root < database/schema.sql
mysql -h 127.0.0.1 -u root < database/create_user.sql
```

Skrip tersebut membuat:

- Database `smart_laundry` dengan 5 tabel: `pelanggan`, `layanan`, `transaksi`, `transaksi_detail`, `pembayaran`.
- User aplikasi `smartlaundry_app` dengan kata sandi `admin` untuk host `localhost` dan `127.0.0.1`.
- Master data awal:
  - Pelanggan: `P001`, `P002`, `P003`, `UMUM`.
  - Layanan: `L001` Cuci Setrika, `L002` Cuci Kering, `L003` Setrika Saja, `L004` Bedcover.

Tidak ada data transaksi contoh yang di-seed; tabel transaksi, detail, dan pembayaran dibuat kosong.

Koneksi database ada di `config/database.php` dan dapat disesuaikan lewat environment variable `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, dan `DB_PASS`. Default-nya:

```text
host     : 127.0.0.1
port     : 3306
database : smart_laundry
user     : smartlaundry_app
password : admin
```

## 2. Menjalankan Server

Dari folder `smartlaundry_api`:

```bash
php -S 0.0.0.0:8000
```

Atau dari root project:

```bash
php -S 0.0.0.0:8000 -t smartlaundry_api
```

Base URL lokal: `http://localhost:8000`.

## 3. Endpoint

Semua response memakai format JSON:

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

Import file:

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
