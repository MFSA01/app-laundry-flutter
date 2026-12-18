# MODUL PEMBELAJARAN 12: INTEGRASI FLUTTER DENGAN REST API DAN DATABASE MYSQL

**Mata Kuliah:** Bahasa Pemrograman II (S1 SI)  
**Dosen Pengampu:** Stevi Ema Wijayanti  
**Tanggal:** 23 November 2026  

---

## A. DESKRIPSI MODUL

Modul 12 merupakan kelanjutan dari Modul 11 yang membahas *asynchronous programming*, HTTP Request, JSON, REST API, serta pengambilan data pelanggan dan layanan menggunakan *mock API* berbasis PHP.

Pada modul ini, mahasiswa mulai mengembangkan aplikasi **SmartLaundry** menjadi aplikasi *full stack* yang terintegrasi dengan database **MySQL**. Data yang sebelumnya disimpan sementara dalam memori atau dituliskan langsung pada *source code* PHP akan disimpan secara permanen dalam database.

Mahasiswa akan mempelajari operasi **Create, Read, Update, dan Delete (CRUD)**, pembuatan backend REST API menggunakan PHP, serta integrasi antara Flutter, PHP, dan MySQL. Praktikum juga mencakup penyimpanan transaksi laundry, pembayaran lunas, pembayaran DP, bayar nanti, serta pengambilan riwayat transaksi.

## B. CAPAIAN PEMBELAJARAN

Setelah mengikuti pembelajaran, mahasiswa mampu:
1. Menjelaskan arsitektur aplikasi mobile berbasis *client-server*.
2. Memahami konsep CRUD dalam sistem informasi.
3. Merancang struktur database relasional untuk aplikasi SmartLaundry.
4. Menghubungkan PHP dengan database MySQL.
5. Membuat REST API menggunakan PHP dan MySQL.
6. Mengimplementasikan HTTP `GET`, `POST`, `PUT`, dan `DELETE`.
7. Menggunakan *prepared statement* untuk mengakses database.
8. Mengirim data dari Flutter ke REST API menggunakan JSON.
9. Mengimplementasikan CRUD data pelanggan dan layanan.
10. Menyimpan transaksi yang memiliki beberapa item laundry.
11. Mengimplementasikan pembayaran lunas, DP, dan bayar nanti.
12. Memahami konsep *database transaction*, `commit`, dan `rollback`.
13. Mengintegrasikan Provider dengan operasi penyimpanan data.
14. Menangani keberhasilan dan kegagalan penyimpanan data.

## C. TARGET PENGEMBANGAN PROJECT

### Perubahan Utama dari Modul 11

| Komponen | Modul 11 | Modul 12 |
| :--- | :--- | :--- |
| **Backend** | Mock API PHP | REST API PHP dan MySQL |
| **Data pelanggan** | Dummy response JSON | Database permanen |
| **Data layanan** | Array PHP | Master layanan MySQL |
| **HTTP Method** | `GET` | `GET`, `POST`, `PUT`, `DELETE` |
| **Tambah pelanggan** | Memori aplikasi | Database MySQL |
| **Transaksi** | Draft pada Provider | Disimpan ke database |
| **Pembayaran** | Preview | Lunas, DP, bayar nanti |
| **Riwayat transaksi** | Dummy data | Data dari server |
| **Validasi** | Flutter | Flutter dan backend |
| **Authentication** | Dummy login | Tetap dummy, dikembangkan Modul 13 |

---

# BAGIAN 1: PERTEMUAN 23 – TEORI

## 1. ARSITEKTUR APLIKASI CLIENT-SERVER

Aplikasi SmartLaundry menggunakan arsitektur *client-server* (*Three-tier architecture*) yang memisahkan antarmuka pengguna, pemrosesan *business logic*, dan penyimpanan data:

1. **Presentation Layer (Flutter – Android / iOS):**
   * Menampilkan antarmuka aplikasi (UI, Form).
   * Menerima input pengguna & melakukan validasi awal.
   * Mengelola state menggunakan Provider.
   * Mengirim HTTP request & menampilkan hasil dari server.
2. **Application Layer (PHP – REST API):**
   * Menerima request dari Flutter.
   * Melakukan validasi data & memproses aturan bisnis (*business logic*).
   * Menghitung total transaksi.
   * Menjalankan query database & menghasilkan response JSON.
3. **Data Layer (MySQL Database):**
   * Menyimpan data pelanggan, layanan, transaksi, detail transaksi, pembayaran, stok, dan pengguna dalam bentuk tabel dan relasi.

## 2. KONSEP CRUD

| Operasi | Deskripsi | SQL | HTTP Method | Contoh Pelanggan | Contoh Layanan |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Create** | Menambahkan data | `INSERT` | `POST` | Menambah pelanggan | Menambah layanan |
| **Read** | Mengambil data | `SELECT` | `GET` | Menampilkan pelanggan | Menampilkan tarif |
| **Update** | Memperbarui data | `UPDATE` | `PUT` / `PATCH` | Mengubah nomor WhatsApp | Mengubah tarif |
| **Delete** | Menghapus data | `DELETE` | `DELETE` | Menghapus/menonaktifkan pelanggan | Menonaktifkan layanan |

> **Catatan:** Pada transaksi keuangan, operasi `DELETE` tidak sebaiknya digunakan secara sembarangan. Transaksi yang sudah tercatat sebaiknya dipertahankan untuk kebutuhan audit dan menggunakan mekanisme pembatalan dengan riwayat yang jelas.

## 3. PERSISTENT DATA DAN IN-MEMORY DATA

| In-Memory Data | Persistent Data |
| :--- | :--- |
| Disimpan pada memori | Disimpan pada media penyimpanan |
| Bersifat sementara (hilang saat aplikasi ditutup) | Dapat bertahan setelah aplikasi ditutup |
| Menggunakan `List`, `Map`, `Provider` | Menggunakan database (MySQL) |
| Cocok untuk draft transaksi | Cocok untuk data pelanggan dan transaksi |
| Tidak otomatis tersedia di perangkat lain | Dapat diakses melalui server |

## 4. DATABASE RELASIONAL & RELASI ANTAR TABEL

Konsep penting database relasional:
* **Table:** Tempat menyimpan kumpulan data.
* **Column:** Atribut suatu data.
* **Row:** Satu record data.
* **Primary Key:** Identitas unik suatu record.
* **Foreign Key:** Penghubung dengan tabel lain.
* **Unique Key:** Mencegah duplikasi nilai tertentu.
* **Index:** Membantu meningkatkan efisiensi pencarian.
* **Constraint:** Aturan untuk menjaga konsistensi data.

### Relasi Antar Tabel SmartLaundry

| Relasi | Kardinalitas |
| :--- | :--- |
| `pelanggan` $\rightarrow$ `transaksi` | One-to-Many ($1:N$) |
| `transaksi` $\rightarrow$ `transaksi_detail` | One-to-Many ($1:N$) |
| `layanan` $\rightarrow$ `transaksi_detail` | One-to-Many ($1:N$) |
| `transaksi` $\rightarrow$ `pembayaran` | One-to-Many ($1:N$) |

## 5. PREPARED STATEMENT

*Prepared statement* memisahkan instruksi SQL dari parameter data untuk mencegah **SQL Injection**.

```php
// Tidak disarankan (rentan SQL Injection):
$sql = "SELECT * FROM pelanggan WHERE nama = '$nama'";

// Disarankan (menggunakan PDO Prepared Statement):
$stmt = $pdo->prepare("SELECT * FROM pelanggan WHERE nama = ?");
$stmt->execute([$nama]);
```

## 6. DATABASE TRANSACTION

*Database transaction* memperlakukan sekumpulan operasi SQL (misal: `INSERT transaksi`, `INSERT transaksi_detail`, dan `INSERT pembayaran`) sebagai satu kesatuan pekerjaan agar tidak terjadi data tersimpan sebagian jika terjadi error.

```php
try {
    $pdo->beginTransaction();

    // Simpan transaksi, detail, dan pembayaran

    $pdo->commit();
} catch (Throwable $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    throw $e;
}
```

| Method | Fungsi |
| :--- | :--- |
| `beginTransaction()` | Memulai database transaction |
| `commit()` | Menyimpan seluruh perubahan |
| `rollBack()` | Membatalkan perubahan yang belum di-commit |

## 7. VALIDASI CLIENT DAN SERVER

* **Validasi Flutter (Client):** Memberikan respons cepat kepada pengguna dan memeriksa input form, namun dapat dilewati oleh client lain (seperti Postman).
* **Validasi Backend (Server):** Menjaga integritas data, memeriksa seluruh request, dan wajib mengambil harga resmi dari tabel `layanan` serta menghitung kembali subtotal. Backend tidak boleh langsung mempercayai nominal tagihan yang dikirim oleh Flutter.

---

# BAGIAN 2: PERTEMUAN 24 – PRAKTIKUM

## PRAKTIKUM 1 – PERSIAPAN ENVIRONMENT

Software yang diperlukan: Visual Studio Code, Flutter SDK, Android Emulator, PHP 8.x, MySQL 8.x / MariaDB, XAMPP / Laragon, phpMyAdmin, dan Postman.

## PRAKTIKUM 2 – MEMBUAT DATABASE

```sql
CREATE DATABASE smart_laundry
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE smart_laundry;
```

## PRAKTIKUM 3 – MEMBUAT TABEL PELANGGAN

```sql
CREATE TABLE pelanggan (
    id VARCHAR(40) PRIMARY KEY,
    nama VARCHAR(100) NOT NULL,
    nomor_whatsapp VARCHAR(15) NULL,
    alamat TEXT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_whatsapp (nomor_whatsapp)
) ENGINE=InnoDB;

INSERT INTO pelanggan (id, nama, nomor_whatsapp, alamat) VALUES
('P001', 'Nadia Putri', '081200001234', 'Jl. Melati No. 10'),
('P002', 'Budi Santoso', '081322224567', NULL),
('P003', 'Siti Amelia', '081377778888', 'Jl. Mawar No. 5'),
('UMUM', 'Pelanggan Umum', NULL, NULL);
```

## PRAKTIKUM 4 – MEMBUAT TABEL LAYANAN

```sql
CREATE TABLE layanan (
    id VARCHAR(40) PRIMARY KEY,
    nama VARCHAR(100) NOT NULL,
    satuan ENUM('kg', 'pcs') NOT NULL,
    harga_reguler INT UNSIGNED NOT NULL,
    harga_express INT UNSIGNED NOT NULL,
    aktif TINYINT(1) NOT NULL DEFAULT 1,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

INSERT INTO layanan (id, nama, satuan, harga_reguler, harga_express) VALUES
('L001', 'Cuci Setrika', 'kg', 8000, 12000),
('L002', 'Cuci Kering', 'kg', 6000, 9000),
('L003', 'Setrika Saja', 'kg', 5000, 8000),
('L004', 'Bedcover', 'pcs', 25000, 35000);
```

## PRAKTIKUM 5 – MEMBUAT TABEL TRANSAKSI

```sql
CREATE TABLE transaksi (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    request_id VARCHAR(64) NOT NULL UNIQUE,
    pelanggan_id VARCHAR(40) NOT NULL,
    tanggal_masuk DATETIME DEFAULT CURRENT_TIMESTAMP,
    estimasi_selesai DATETIME NOT NULL,
    subtotal BIGINT UNSIGNED NOT NULL,
    diskon BIGINT UNSIGNED NOT NULL DEFAULT 0,
    total BIGINT UNSIGNED NOT NULL,
    catatan TEXT NULL,
    status_laundry ENUM(
        'Diterima',
        'Dicuci',
        'Disetrika',
        'Siap Diambil',
        'Selesai'
    ) NOT NULL DEFAULT 'Diterima',
    FOREIGN KEY (pelanggan_id) REFERENCES pelanggan(id) ON DELETE RESTRICT
) ENGINE=InnoDB;
```

## PRAKTIKUM 6 – MEMBUAT TABEL TRANSAKSI DETAIL

```sql
CREATE TABLE transaksi_detail (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    transaksi_id BIGINT UNSIGNED NOT NULL,
    layanan_id VARCHAR(40) NOT NULL,
    nama_layanan VARCHAR(100) NOT NULL,
    satuan ENUM('kg', 'pcs') NOT NULL,
    durasi ENUM('Reguler', 'Express') NOT NULL,
    jumlah DECIMAL(10,2) NOT NULL,
    harga INT UNSIGNED NOT NULL,
    subtotal BIGINT UNSIGNED NOT NULL,
    catatan TEXT NULL,
    FOREIGN KEY (transaksi_id) REFERENCES transaksi(id) ON DELETE RESTRICT,
    FOREIGN KEY (layanan_id) REFERENCES layanan(id) ON DELETE RESTRICT
) ENGINE=InnoDB;
```

> **Catatan:** `nama_layanan`, `satuan`, dan `harga` disimpan kembali sebagai *snapshot* agar riwayat transaksi lama tidak ikut berubah ketika tarif master diperbarui di masa depan.

## PRAKTIKUM 7 – MEMBUAT TABEL PEMBAYARAN

```sql
CREATE TABLE pembayaran (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    transaksi_id BIGINT UNSIGNED NOT NULL,
    tanggal_bayar DATETIME DEFAULT CURRENT_TIMESTAMP,
    metode ENUM('Tunai', 'Transfer', 'QRIS') NOT NULL,
    nominal BIGINT UNSIGNED NOT NULL,
    FOREIGN KEY (transaksi_id) REFERENCES transaksi(id) ON DELETE RESTRICT
) ENGINE=InnoDB;
```

## PRAKTIKUM 8 – STRUKTUR PROJECT BACKEND

```text
smartlaundry_api/
├── config/
│   └── database.php
├── helpers/
│   └── response.php
├── pelanggan.php
├── layanan.php
├── transaksi.php
└── pembayaran.php
```

### Rancangan Endpoint

| Method | Endpoint | Fungsi |
| :--- | :--- | :--- |
| `GET` | `/pelanggan.php` | Daftar pelanggan |
| `GET` | `/pelanggan.php?id=P001` | Detail pelanggan |
| `POST` | `/pelanggan.php` | Tambah pelanggan |
| `PUT` | `/pelanggan.php?id=P001` | Edit pelanggan |
| `DELETE` | `/pelanggan.php?id=P001` | Hapus pelanggan |
| `GET` | `/layanan.php` | Daftar layanan aktif |
| `POST` | `/layanan.php` | Tambah layanan |
| `PUT` | `/layanan.php?id=L001` | Edit layanan |
| `DELETE` | `/layanan.php?id=L001` | Nonaktifkan layanan (*soft delete*) |
| `GET` | `/transaksi.php` | Riwayat transaksi |
| `GET` | `/transaksi.php?id=1` | Detail transaksi |
| `POST` | `/transaksi.php` | Simpan transaksi |
| `POST` | `/pembayaran.php` | Pelunasan / pembayaran tambahan |

## PRAKTIKUM 9 – MEMBUAT KONEKSI DATABASE

Buat file `config/database.php`:

```php
<?php
$host = '127.0.0.1';
$dbname = 'smart_laundry';
$username = 'smartlaundry_app';
$password = 'GANTI_PASSWORD_DATABASE';

$dsn = "mysql:host=$host;dbname=$dbname;charset=utf8mb4";

$pdo = new PDO(
    $dsn,
    $username,
    $password,
    [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false
    ]
);

$pdo->exec("SET time_zone = '+07:00'");
```

Buat user database khusus melalui MySQL:

```sql
CREATE USER 'smartlaundry_app'@'localhost' IDENTIFIED BY 'GANTI_PASSWORD_DATABASE';
GRANT SELECT, INSERT, UPDATE, DELETE ON smart_laundry.* TO 'smartlaundry_app'@'localhost';
```

## PRAKTIKUM 10 – MEMBUAT RESPONSE HELPER

Buat file `helpers/response.php`:

```php
<?php
date_default_timezone_set('Asia/Jakarta');
header('Content-Type: application/json; charset=utf-8');

class ApiException extends RuntimeException
{
    public int $status;

    public function __construct(int $status, string $message)
    {
        parent::__construct($message);
        $this->status = $status;
    }
}

function response(
    bool $success,
    string $message,
    $data = null,
    int $status = 200
) {
    http_response_code($status);
    echo json_encode([
        'success' => $success,
        'message' => $message,
        'data' => $data
    ], JSON_UNESCAPED_UNICODE);
    exit;
}

function getBody(): array
{
    try {
        $body = json_decode(
            file_get_contents('php://input'),
            true,
            512,
            JSON_THROW_ON_ERROR
        );

        if (!is_array($body)) {
            throw new ApiException(400, 'Body harus berupa object JSON');
        }

        return $body;
    } catch (JsonException $e) {
        throw new ApiException(400, 'Format JSON tidak valid');
    }
}

set_exception_handler(function (Throwable $e) {
    if ($e instanceof ApiException) {
        response(false, $e->getMessage(), null, $e->status);
    }

    if ($e instanceof PDOException && ($e->errorInfo[0] ?? '') === '23000') {
        response(false, 'Data duplikat atau masih digunakan', null, 409);
    }

    error_log($e->getMessage());
    response(false, 'Terjadi kesalahan pada server', null, 500);
});
```

## PRAKTIKUM 11 – MEMBUAT CRUD API PELANGGAN

Ubah file `pelanggan.php`:

```php
<?php
require_once 'helpers/response.php';
require_once 'config/database.php';

$method = $_SERVER['REQUEST_METHOD'];
$id = $_GET['id'] ?? null;

function validasiPelanggan(array $data): array
{
    $nama = trim($data['nama'] ?? '');
    $nomor = trim($data['nomor_whatsapp'] ?? '');
    $alamat = trim($data['alamat'] ?? '');

    if (mb_strlen($nama) < 3 || mb_strlen($nama) > 100) {
        throw new ApiException(422, 'Nama harus terdiri dari 3-100 karakter');
    }

    if (!preg_match('/^\d{10,15}$/', $nomor)) {
        throw new ApiException(422, 'Nomor WhatsApp harus 10-15 digit');
    }

    return [
        $nama,
        $nomor,
        $alamat === '' ? null : $alamat
    ];
}

if ($method === 'GET') {
    if ($id !== null) {
        $stmt = $pdo->prepare("SELECT * FROM pelanggan WHERE id = ?");
        $stmt->execute([$id]);
        $data = $stmt->fetch();

        if (!$data) {
            response(false, 'Pelanggan tidak ditemukan', null, 404);
        }
    } else {
        $stmt = $pdo->query("SELECT * FROM pelanggan ORDER BY nama ASC");
        $data = $stmt->fetchAll();
    }

    response(true, 'Data berhasil diperoleh', $data);
}

if ($method === 'POST') {
    $data = getBody();
    [$nama, $nomor, $alamat] = validasiPelanggan($data);
    $idBaru = bin2hex(random_bytes(16));

    $stmt = $pdo->prepare(
        "INSERT INTO pelanggan (id, nama, nomor_whatsapp, alamat) VALUES (?, ?, ?, ?)"
    );
    $stmt->execute([$idBaru, $nama, $nomor, $alamat]);

    response(
        true,
        'Pelanggan berhasil ditambahkan',
        [
            'id' => $idBaru,
            'nama' => $nama,
            'nomor_whatsapp' => $nomor,
            'alamat' => $alamat
        ],
        201
    );
}

if ($method === 'PUT') {
    if (!$id || $id === 'UMUM') {
        response(false, 'ID pelanggan tidak valid', null, 422);
    }

    $stmt = $pdo->prepare("SELECT id FROM pelanggan WHERE id = ?");
    $stmt->execute([$id]);
    if (!$stmt->fetch()) {
        response(false, 'Pelanggan tidak ditemukan', null, 404);
    }

    [$nama, $nomor, $alamat] = validasiPelanggan(getBody());

    $stmt = $pdo->prepare(
        "UPDATE pelanggan SET nama = ?, nomor_whatsapp = ?, alamat = ? WHERE id = ?"
    );
    $stmt->execute([$nama, $nomor, $alamat, $id]);

    response(
        true,
        'Pelanggan berhasil diperbarui',
        [
            'id' => $id,
            'nama' => $nama,
            'nomor_whatsapp' => $nomor,
            'alamat' => $alamat
        ]
    );
}

if ($method === 'DELETE') {
    if (!$id || $id === 'UMUM') {
        response(false, 'Pelanggan tidak dapat dihapus', null, 422);
    }

    $stmt = $pdo->prepare("DELETE FROM pelanggan WHERE id = ?");
    $stmt->execute([$id]);

    if ($stmt->rowCount() === 0) {
        response(false, 'Pelanggan tidak ditemukan', null, 404);
    }

    response(true, 'Pelanggan berhasil dihapus');
}

response(false, 'Method tidak diizinkan', null, 405);
```

## PRAKTIKUM 12 – MEMBUAT CRUD API LAYANAN

Buat/ubah file `layanan.php`:

```php
<?php
require_once 'helpers/response.php';
require_once 'config/database.php';

$method = $_SERVER['REQUEST_METHOD'];
$id = $_GET['id'] ?? null;

if ($method === 'GET') {
    $stmt = $pdo->query("SELECT * FROM layanan WHERE aktif = 1 ORDER BY nama ASC");
    response(true, 'Data layanan berhasil diperoleh', $stmt->fetchAll());
}

if ($method === 'POST' || $method === 'PUT') {
    $data = getBody();
    $nama = trim($data['nama'] ?? '');
    $satuan = $data['satuan'] ?? '';
    $reguler = filter_var($data['harga_reguler'] ?? null, FILTER_VALIDATE_INT);
    $express = filter_var($data['harga_express'] ?? null, FILTER_VALIDATE_INT);

    if (
        $nama === '' ||
        mb_strlen($nama) > 100 ||
        !in_array($satuan, ['kg', 'pcs'], true) ||
        $reguler === false ||
        $express === false ||
        $reguler <= 0 ||
        $express <= 0
    ) {
        response(false, 'Data layanan tidak valid', null, 422);
    }

    if ($method === 'POST') {
        $id = bin2hex(random_bytes(16));
        $stmt = $pdo->prepare(
            "INSERT INTO layanan (id, nama, satuan, harga_reguler, harga_express) VALUES (?, ?, ?, ?, ?)"
        );
        $stmt->execute([$id, $nama, $satuan, $reguler, $express]);
    } else {
        $stmt = $pdo->prepare("SELECT id FROM layanan WHERE id = ? AND aktif = 1");
        $stmt->execute([$id]);
        if (!$stmt->fetch()) {
            response(false, 'Layanan tidak ditemukan', null, 404);
        }

        $stmt = $pdo->prepare(
            "UPDATE layanan SET nama = ?, satuan = ?, harga_reguler = ?, harga_express = ? WHERE id = ?"
        );
        $stmt->execute([$nama, $satuan, $reguler, $express, $id]);
    }

    response(
        true,
        'Layanan berhasil disimpan',
        ['id' => $id],
        $method === 'POST' ? 201 : 200
    );
}

if ($method === 'DELETE') {
    $stmt = $pdo->prepare("UPDATE layanan SET aktif = 0 WHERE id = ? AND aktif = 1");
    $stmt->execute([$id]);

    if ($stmt->rowCount() === 0) {
        response(false, 'Layanan aktif tidak ditemukan', null, 404);
    }

    response(true, 'Layanan berhasil dinonaktifkan');
}

response(false, 'Method tidak diizinkan', null, 405);
```

> **Soft Delete:** Data layanan tidak dihapus secara fisik, melainkan dinonaktifkan (`aktif = 0`) agar riwayat transaksi tetap terjaga.

## PRAKTIKUM 13 – PENGUJIAN CRUD DENGAN POSTMAN

Jalankan server PHP lokal:

```bash
php -S 0.0.0.0:8000
```

Contoh pengujian `POST http://localhost:8000/pelanggan.php` (Body $\rightarrow$ raw $\rightarrow$ JSON):

```json
{
  "nama": "Andi Pratama",
  "nomor_whatsapp": "081455556666",
  "alamat": "Jl. Kenanga No. 15"
}
```

## PRAKTIKUM 14 – STRUKTUR PROJECT FLUTTER

```text
lib/
├── main.dart
├── config/
│   └── api_config.dart                  [UPDATE]
├── models/
│   ├── pelanggan.dart
│   ├── layanan.dart
│   ├── item_laundry.dart
│   └── transaksi.dart                   [BARU]
├── services/
│   ├── api_service.dart                 [UPDATE]
│   ├── customer_service.dart            [UPDATE]
│   ├── laundry_service.dart             [UPDATE]
│   └── transaction_service.dart         [BARU]
├── providers/
│   ├── customer_provider.dart           [UPDATE]
│   ├── service_provider.dart
│   └── transaction_provider.dart        [UPDATE]
├── screens/
│   ├── customer_screen.dart             [UPDATE]
│   ├── add_customer_screen.dart         [UPDATE]
│   ├── customer_management_screen.dart  [BARU]
│   ├── transaction_screen.dart          [UPDATE]
│   ├── payment_screen.dart              [BARU]
│   ├── transaction_list_screen.dart     [BARU]
│   └── transaction_success_screen.dart  [BARU]
├── widgets/
├── utils/
└── theme/
```

## PRAKTIKUM 15 – MEMPERBARUI API CONFIG

File `lib/config/api_config.dart`:

```dart
class ApiConfig {
  static const String baseUrl = 'http://10.0.2.2:8000';

  static const String pelanggan = '$baseUrl/pelanggan.php';
  static const String layanan = '$baseUrl/layanan.php';
  static const String transaksi = '$baseUrl/transaksi.php';
  static const String pembayaran = '$baseUrl/pembayaran.php';
}
```

## PRAKTIKUM 16 – MENGEMBANGKAN API SERVICE

Ubah file `lib/services/api_service.dart` agar mendukung `GET`, `POST`, `PUT`, dan `DELETE`:

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final int statusCode;

  const ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}

class ApiService {
  static Future<dynamic> request(
    String method,
    String url, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse(url);
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    final request = http.Request(method, uri);
    request.headers.addAll(headers);

    if (body != null) {
      request.body = jsonEncode(body);
    }

    final response = await (() async {
      final streamed = await request.send();
      return http.Response.fromStream(streamed);
    })().timeout(const Duration(seconds: 15));

    final result = jsonDecode(utf8.decode(response.bodyBytes));

    if (result is! Map<String, dynamic>) {
      throw const FormatException('Format response tidak valid');
    }

    final berhasil = response.statusCode >= 200 &&
        response.statusCode < 300 &&
        result['success'] == true;

    if (!berhasil) {
      throw ApiException(
        result['message']?.toString() ?? 'Request gagal',
        response.statusCode,
      );
    }

    return result['data'];
  }

  static Future<List<dynamic>> getList(String url) async {
    final data = await request('GET', url);
    if (data is! List) {
      throw const FormatException('Data API harus berupa List');
    }
    return data;
  }

  static Future<dynamic> post(String url, Map<String, dynamic> body) {
    return request('POST', url, body: body);
  }

  static Future<dynamic> put(String url, Map<String, dynamic> body) {
    return request('PUT', url, body: body);
  }

  static Future<dynamic> delete(String url) {
    return request('DELETE', url);
  }
}
```

## PRAKTIKUM 17 – MENGEMBANGKAN CUSTOMER SERVICE

Ubah file `lib/services/customer_service.dart`:

```dart
import '../config/api_config.dart';
import '../models/pelanggan.dart';
import 'api_service.dart';

class CustomerService {
  Future<List<Pelanggan>> getPelanggan() async {
    final data = await ApiService.getList(ApiConfig.pelanggan);
    return data.map((item) {
      return Pelanggan.fromJson(item as Map<String, dynamic>);
    }).toList();
  }

  Future<Pelanggan> tambahPelanggan(Pelanggan pelanggan) async {
    final data = await ApiService.post(
      ApiConfig.pelanggan,
      pelanggan.toJson(),
    );
    return Pelanggan.fromJson(data as Map<String, dynamic>);
  }

  Future<Pelanggan> ubahPelanggan(Pelanggan pelanggan) async {
    final url = Uri.parse(ApiConfig.pelanggan).replace(
      queryParameters: {'id': pelanggan.id},
    );
    final data = await ApiService.put(
      url.toString(),
      pelanggan.toJson(),
    );
    return Pelanggan.fromJson(data as Map<String, dynamic>);
  }

  Future<void> hapusPelanggan(String id) async {
    final url = Uri.parse(ApiConfig.pelanggan).replace(
      queryParameters: {'id': id},
    );
    await ApiService.delete(url.toString());
  }
}
```

## PRAKTIKUM 18 – MEMPERBARUI CUSTOMER PROVIDER

Ubah file `lib/providers/customer_provider.dart`:

```dart
import 'package:flutter/foundation.dart';
import '../models/pelanggan.dart';
import '../services/customer_service.dart';

class CustomerProvider extends ChangeNotifier {
  final _service = CustomerService();

  List<Pelanggan> _pelanggan = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Pelanggan> get pelanggan => List.unmodifiable(_pelanggan);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadPelanggan() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _pelanggan = await _service.getPelanggan();
    } catch (e) {
      _errorMessage = 'Gagal mengambil data pelanggan';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Pelanggan> tambahPelanggan(Pelanggan pelanggan) async {
    final hasil = await _service.tambahPelanggan(pelanggan);
    _pelanggan.add(hasil);
    notifyListeners();
    return hasil;
  }

  Future<Pelanggan> ubahPelanggan(Pelanggan pelanggan) async {
    final hasil = await _service.ubahPelanggan(pelanggan);
    final index = _pelanggan.indexWhere((item) => item.id == hasil.id);
    if (index >= 0) {
      _pelanggan[index] = hasil;
    }
    notifyListeners();
    return hasil;
  }

  Future<void> hapusPelanggan(String id) async {
    await _service.hapusPelanggan(id);
    _pelanggan.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  List<Pelanggan> cariPelanggan(String keyword) {
    final query = keyword.trim().toLowerCase();
    return _pelanggan.where((item) {
      return item.nama.toLowerCase().contains(query) ||
          item.nomorWhatsApp.contains(query);
    }).toList();
  }
}
```

## PRAKTIKUM 19 – MENGINTEGRASIKAN FORM TAMBAH DAN EDIT PELANGGAN

Pada `lib/screens/add_customer_screen.dart`:
* Tambahkan parameter opsional `final Pelanggan? pelangganAwal;` pada constructor.
* Isi controller pada `initState()` apabila `pelangganAwal != null`.
* Tambahkan state `bool isSaving = false;` untuk mencegah *double submit*.
* Pada `simpanPelanggan()`, panggil `provider.tambahPelanggan(pelanggan)` atau `provider.ubahPelanggan(pelanggan)` di dalam blok `try-catch-finally`.
* Pada `customer_screen.dart`, hapus pemanggilan `tambahPelangganLokal(hasil)`.

## PRAKTIKUM 20 – MEMBUAT HALAMAN MANAJEMEN PELANGGAN

Buat file `lib/screens/customer_management_screen.dart` yang menampilkan daftar pelanggan dengan fitur pencarian, *pull-to-refresh*, tombol tambah (`FloatingActionButton.extended`), tombol edit, dan tombol hapus dengan konfirmasi `AlertDialog` (kecuali untuk pelanggan `'UMUM'`).

## PRAKTIKUM 21 – CRUD LAYANAN PADA FLUTTER

Tambahkan method `tambahLayanan`, `ubahLayanan`, dan `hapusLayanan` pada `lib/services/laundry_service.dart`, kemudian buat halaman **Master Layanan** dengan mengadaptasi pola `CustomerManagementScreen`.

---

## TRANSAKSI DAN PEMBAYARAN

### Business Logic Pembayaran

| Jenis | Ketentuan |
| :--- | :--- |
| **Lunas** | Nominal pembayaran sama dengan total tagihan |
| **DP** | Pembayaran lebih dari 0 tetapi kurang dari total |
| **Bayar Nanti** | Nominal pembayaran 0 |

### Rumus Perhitungan

$$\text{Subtotal} = \sum_{i=1}^{n} (\text{Jumlah}_i \times \text{Harga}_i)$$

$$\text{Total} = \text{Subtotal} - \text{Diskon}$$

$$\text{SisaTagihan} = \text{Total} - \text{TotalDibayar}$$

$$\text{Kembalian} = \text{UangDiterima} - \text{NominalPembayaran}$$

## PRAKTIKUM 22 – MEMBUAT FORM REQUEST TRANSAKSI

Contoh payload JSON untuk `POST /transaksi.php`:

```json
{
  "request_id": "smartlaundry-demo-001",
  "pelanggan_id": "P001",
  "estimasi_selesai": "2026-12-18 17:00:00",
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

## PRAKTIKUM 23 & 24 – API PENYIMPANAN & RIWAYAT TRANSAKSI (`transaksi.php`)

Buat file `transaksi.php`:

```php
<?php
require_once 'helpers/response.php';
require_once 'config/database.php';

$method = $_SERVER['REQUEST_METHOD'];

function invoice($id): string
{
    return 'INV-' . str_pad((string)$id, 6, '0', STR_PAD_LEFT);
}

function getStatusBayar(int $total, int $dibayar): string
{
    if ($dibayar >= $total) {
        return 'Lunas';
    }
    if ($dibayar === 0) {
        return 'Belum Bayar';
    }
    return 'DP';
}

if ($method === 'POST') {
    $data = getBody();
    $requestId = $data['request_id'] ?? '';
    $pelangganId = $data['pelanggan_id'] ?? '';
    $items = $data['items'] ?? [];
    $estimasi = $data['estimasi_selesai'] ?? '';
    $catatan = $data['catatan'] ?? null;
    $diskon = filter_var($data['diskon'] ?? 0, FILTER_VALIDATE_INT);

    if (
        !is_string($requestId) ||
        $requestId === '' ||
        strlen($requestId) > 64 ||
        $pelangganId === '' ||
        !is_array($items) ||
        empty($items) ||
        count($items) > 100 ||
        $diskon === false ||
        $diskon < 0
    ) {
        response(false, 'Data transaksi tidak valid', null, 422);
    }

    $waktu = DateTime::createFromFormat('!Y-m-d H:i:s', $estimasi);
    if (
        !$waktu ||
        $waktu->format('Y-m-d H:i:s') !== $estimasi ||
        $waktu < new DateTime()
    ) {
        response(false, 'Estimasi selesai tidak valid', null, 422);
    }

    try {
        $pdo->beginTransaction();

        $stmt = $pdo->prepare("SELECT id FROM pelanggan WHERE id = ?");
        $stmt->execute([$pelangganId]);
        if (!$stmt->fetch()) {
            throw new ApiException(422, 'Pelanggan tidak ditemukan');
        }

        $subtotal = 0;
        $detail = [];

        foreach ($items as $item) {
            $layananId = $item['layanan_id'] ?? '';
            $durasi = $item['durasi'] ?? '';
            $jumlah = filter_var($item['jumlah'] ?? null, FILTER_VALIDATE_FLOAT);

            if (
                !in_array($durasi, ['Reguler', 'Express'], true) ||
                $jumlah === false ||
                !is_finite($jumlah) ||
                $jumlah <= 0 ||
                $jumlah > 10000
            ) {
                throw new ApiException(422, 'Item laundry tidak valid');
            }

            $stmt = $pdo->prepare("SELECT * FROM layanan WHERE id = ? AND aktif = 1 FOR UPDATE");
            $stmt->execute([$layananId]);
            $layanan = $stmt->fetch();

            if (!$layanan) {
                throw new ApiException(422, 'Layanan tidak ditemukan');
            }

            if ($layanan['satuan'] === 'pcs' && floor($jumlah) != $jumlah) {
                throw new ApiException(422, 'Jumlah pcs harus bilangan bulat');
            }

            if ($layanan['satuan'] === 'kg' && fmod($jumlah * 2, 1) != 0) {
                throw new ApiException(422, 'Berat harus kelipatan 0,5 kg');
            }

            $harga = $durasi === 'Express'
                ? (int)$layanan['harga_express']
                : (int)$layanan['harga_reguler'];

            $hargaClient = filter_var($item['harga'] ?? null, FILTER_VALIDATE_INT);
            if ($hargaClient !== $harga) {
                throw new ApiException(409, 'Tarif layanan berubah. Perbarui item transaksi.');
            }

            $subtotalItem = (int)round($jumlah * $harga);
            $subtotal += $subtotalItem;

            $detail[] = [
                'layanan_id' => $layananId,
                'nama_layanan' => $layanan['nama'],
                'satuan' => $layanan['satuan'],
                'durasi' => $durasi,
                'jumlah' => $jumlah,
                'harga' => $harga,
                'subtotal' => $subtotalItem,
                'catatan' => $item['catatan'] ?? null
            ];
        }

        if ($diskon > $subtotal) {
            throw new ApiException(422, 'Diskon melebihi subtotal');
        }

        $total = $subtotal - $diskon;
        $bayar = $data['pembayaran'] ?? [];
        $jenis = $bayar['jenis'] ?? '';
        $metode = $bayar['metode'] ?? null;
        $nominal = filter_var($bayar['nominal'] ?? null, FILTER_VALIDATE_INT);

        if ($nominal === false || $nominal < 0 || $nominal > $total) {
            throw new ApiException(422, 'Nominal pembayaran tidak valid');
        }

        $valid = match ($jenis) {
            'Lunas' => $nominal === $total,
            'DP' => $nominal > 0 && $nominal < $total,
            'Bayar Nanti' => $nominal === 0 && $total > 0,
            default => false
        };

        if (!$valid) {
            throw new ApiException(422, 'Jenis pembayaran tidak sesuai');
        }

        if ($nominal > 0 && !in_array($metode, ['Tunai', 'Transfer', 'QRIS'], true)) {
            throw new ApiException(422, 'Metode pembayaran tidak valid');
        }

        $stmt = $pdo->prepare(
            "INSERT INTO transaksi (request_id, pelanggan_id, estimasi_selesai, subtotal, diskon, total, catatan)
             VALUES (?, ?, ?, ?, ?, ?, ?)"
        );
        $stmt->execute([$requestId, $pelangganId, $estimasi, $subtotal, $diskon, $total, $catatan]);
        $transaksiId = $pdo->lastInsertId();

        $stmt = $pdo->prepare(
            "INSERT INTO transaksi_detail (transaksi_id, layanan_id, nama_layanan, satuan, durasi, jumlah, harga, subtotal, catatan)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)"
        );
        foreach ($detail as $item) {
            $stmt->execute([
                $transaksiId,
                $item['layanan_id'],
                $item['nama_layanan'],
                $item['satuan'],
                $item['durasi'],
                $item['jumlah'],
                $item['harga'],
                $item['subtotal'],
                $item['catatan']
            ]);
        }

        if ($nominal > 0) {
            $stmt = $pdo->prepare(
                "INSERT INTO pembayaran (transaksi_id, metode, nominal) VALUES (?, ?, ?)"
            );
            $stmt->execute([$transaksiId, $metode, $nominal]);
        }

        $pdo->commit();

        response(
            true,
            'Transaksi berhasil disimpan',
            [
                'id' => $transaksiId,
                'invoice' => invoice($transaksiId),
                'subtotal' => $subtotal,
                'diskon' => $diskon,
                'total' => $total,
                'dibayar' => $nominal,
                'sisa' => $total - $nominal,
                'status_pembayaran' => getStatusBayar($total, $nominal)
            ],
            201
        );
    } catch (Throwable $e) {
        if ($pdo->inTransaction()) {
            $pdo->rollBack();
        }
        throw $e;
    }
}

if ($method === 'GET') {
    $id = $_GET['id'] ?? null;

    $sql = "
        SELECT
            t.*,
            p.nama AS nama_pelanggan,
            COALESCE(b.dibayar, 0) AS dibayar
        FROM transaksi t
        JOIN pelanggan p ON p.id = t.pelanggan_id
        LEFT JOIN (
            SELECT transaksi_id, SUM(nominal) AS dibayar
            FROM pembayaran
            GROUP BY transaksi_id
        ) b ON b.transaksi_id = t.id
    ";

    if ($id !== null) {
        $sql .= " WHERE t.id = ?";
        $stmt = $pdo->prepare($sql);
        $stmt->execute([$id]);
    } else {
        $sql .= " ORDER BY t.id DESC";
        $stmt = $pdo->query($sql);
    }

    $data = $stmt->fetchAll();

    foreach ($data as &$item) {
        $item['invoice'] = invoice($item['id']);
        $item['sisa'] = (int)$item['total'] - (int)$item['dibayar'];
        $item['status_pembayaran'] = getStatusBayar((int)$item['total'], (int)$item['dibayar']);
    }
    unset($item);

    if ($id !== null) {
        if (empty($data)) {
            response(false, 'Transaksi tidak ditemukan', null, 404);
        }

        $hasil = $data[0];

        $stmt = $pdo->prepare("SELECT * FROM transaksi_detail WHERE transaksi_id = ?");
        $stmt->execute([$id]);
        $hasil['items'] = $stmt->fetchAll();

        $stmt = $pdo->prepare("SELECT * FROM pembayaran WHERE transaksi_id = ? ORDER BY id ASC");
        $stmt->execute([$id]);
        $hasil['pembayaran'] = $stmt->fetchAll();

        response(true, 'Detail transaksi berhasil diperoleh', $hasil);
    }

    response(true, 'Riwayat transaksi berhasil diperoleh', $data);
}

response(false, 'Method tidak diizinkan', null, 405);
```

## PRAKTIKUM 25 – API PELUNASAN TRANSAKSI (`pembayaran.php`)

```php
<?php
require_once 'helpers/response.php';
require_once 'config/database.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    response(false, 'Method tidak diizinkan', null, 405);
}

$data = getBody();
$id = $data['transaksi_id'] ?? null;
$metode = $data['metode'] ?? '';
$nominal = filter_var($data['nominal'] ?? null, FILTER_VALIDATE_INT);

if (
    !$id ||
    $nominal === false ||
    $nominal <= 0 ||
    !in_array($metode, ['Tunai', 'Transfer', 'QRIS'], true)
) {
    response(false, 'Data pembayaran tidak valid', null, 422);
}

try {
    $pdo->beginTransaction();

    $stmt = $pdo->prepare("SELECT total FROM transaksi WHERE id = ? FOR UPDATE");
    $stmt->execute([$id]);
    $transaksi = $stmt->fetch();

    if (!$transaksi) {
        throw new ApiException(404, 'Transaksi tidak ditemukan');
    }

    $stmt = $pdo->prepare("SELECT COALESCE(SUM(nominal), 0) FROM pembayaran WHERE transaksi_id = ?");
    $stmt->execute([$id]);
    $dibayar = (int)$stmt->fetchColumn();

    $sisa = (int)$transaksi['total'] - $dibayar;
    if ($nominal > $sisa) {
        throw new ApiException(422, 'Pembayaran melebihi sisa tagihan');
    }

    $stmt = $pdo->prepare("INSERT INTO pembayaran (transaksi_id, metode, nominal) VALUES (?, ?, ?)");
    $stmt->execute([$id, $metode, $nominal]);

    $pdo->commit();

    response(
        true,
        'Pembayaran berhasil disimpan',
        [
            'transaksi_id' => $id,
            'dibayar' => $dibayar + $nominal,
            'sisa' => $sisa - $nominal,
            'status_pembayaran' => ($sisa - $nominal) === 0 ? 'Lunas' : 'DP'
        ],
        201
    );
} catch (Throwable $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    throw $e;
}
```

## PRAKTIKUM 26 – MEMBUAT MODEL TRANSAKSI (`lib/models/transaksi.dart`)

```dart
class Transaksi {
  final String id;
  final String invoice;
  final String namaPelanggan;
  final int subtotal;
  final int diskon;
  final int total;
  final int dibayar;
  final int sisa;
  final String statusLaundry;
  final String statusPembayaran;

  const Transaksi({
    required this.id,
    required this.invoice,
    required this.namaPelanggan,
    required this.subtotal,
    required this.diskon,
    required this.total,
    required this.dibayar,
    required this.sisa,
    required this.statusLaundry,
    required this.statusPembayaran,
  });

  factory Transaksi.fromJson(Map<String, dynamic> json) {
    return Transaksi(
      id: json['id'].toString(),
      invoice: json['invoice'].toString(),
      namaPelanggan: json['nama_pelanggan'] as String? ?? '',
      subtotal: int.parse(json['subtotal'].toString()),
      diskon: int.parse(json['diskon'].toString()),
      total: int.parse(json['total'].toString()),
      dibayar: int.parse(json['dibayar'].toString()),
      sisa: int.parse(json['sisa'].toString()),
      statusLaundry: json['status_laundry'] as String? ?? 'Diterima',
      statusPembayaran: json['status_pembayaran'] as String,
    );
  }
}
```

## PRAKTIKUM 27 – MEMBUAT TRANSACTION SERVICE (`lib/services/transaction_service.dart`)

```dart
import '../config/api_config.dart';
import '../models/transaksi.dart';
import 'api_service.dart';

class TransactionService {
  Future<Transaksi> simpanTransaksi(Map<String, dynamic> data) async {
    final hasil = await ApiService.post(ApiConfig.transaksi, data);
    return Transaksi.fromJson(hasil as Map<String, dynamic>);
  }

  Future<List<Transaksi>> getTransaksi() async {
    final data = await ApiService.getList(ApiConfig.transaksi);
    return data.map((item) {
      return Transaksi.fromJson(item as Map<String, dynamic>);
    }).toList();
  }

  Future<Map<String, dynamic>> getDetail(String id) async {
    final url = Uri.parse(ApiConfig.transaksi).replace(
      queryParameters: {'id': id},
    );
    final data = await ApiService.request('GET', url.toString());
    return data as Map<String, dynamic>;
  }

  Future<void> tambahPembayaran({
    required String transaksiId,
    required String metode,
    required int nominal,
  }) async {
    await ApiService.post(
      ApiConfig.pembayaran,
      {
        'transaksi_id': transaksiId,
        'metode': metode,
        'nominal': nominal,
      },
    );
  }
}
```

## PRAKTIKUM 28 – MENYIAPKAN DRAFT REQUEST

Pada `TransactionProvider`:
* Tambahkan `buatRequestId()` menggunakan `Random.secure()` untuk menghasilkan *request ID* unik (32 karakter hex) agar transaksi tidak tersimpan ganda.
* Tambahkan utility `formatTanggalMysql(DateTime value)` dengan format `YYYY-MM-DD HH:mm:ss`.

## PRAKTIKUM 29 – MEMBUAT HALAMAN PEMBAYARAN (`lib/screens/payment_screen.dart`)

Menggantikan `PaymentPreviewScreen` dari Modul 10 dengan fitur:
* Input diskon, pilihan jenis pembayaran (`Lunas`, `DP`, `Bayar Nanti`) dengan `SegmentedButton`, input nominal DP, pilihan metode pembayaran (`Tunai`, `Transfer`, `QRIS`), dan input uang diterima.
* Perhitungan otomatis total tagihan, kembalian, dan sisa tagihan.
* Pengiriman data transaksi via `TransactionService().simpanTransaksi(data)`.
* Penguncian tombol (`hasilBelumPasti`) jika terjadi error jaringan agar tidak terjadi transaksi ganda.
* Navigasi ke `TransactionSuccessScreen` menggunakan `Navigator.pushAndRemoveUntil` hingga route `'/dashboard'`.

## PRAKTIKUM 30 – HALAMAN TRANSAKSI BERHASIL (`lib/screens/transaction_success_screen.dart`)

Menampilkan ikon centang hijau, nomor invoice, ringkasan Total, Dibayar, Sisa Tagihan, Status Pembayaran, serta tombol **Kembali ke Dashboard**.

## PRAKTIKUM 31 – MENAMPILKAN RIWAYAT TRANSAKSI (`lib/screens/transaction_list_screen.dart`)

Menggunakan `FutureBuilder<List<Transaksi>>` yang dipadukan dengan `RefreshIndicator` dan `ApiErrorWidget` untuk menampilkan daftar transaksi dari database MySQL, lalu mengganti placeholder pada `DashboardScreen`.

---

# LATIHAN

1. **Latihan 1 – SQL CRUD Pelanggan:** Menulis query `INSERT`, `SELECT`, `UPDATE`, `DELETE`, pencarian berdasarkan nama, dan `COUNT(*)`.
2. **Latihan 2 – CRUD Master Layanan:** Membuat halaman Flutter untuk mengelola layanan laundry (nama, satuan `kg`/`pcs`, harga Reguler > 0, harga Express > 0).
3. **Latihan 3 – Query Laporan Transaksi:** Menghitung jumlah transaksi, total tagihan, total pemasukan (`COALESCE(SUM(nominal), 0)`), total piutang, dan jumlah transaksi per `status_laundry`.
4. **Latihan 4 – Form Pelunasan:** Membuat halaman Pelunasan Transaksi yang menggunakan `TransactionService.tambahPembayaran()`.

# TUGAS MINGGU 12: FULL STACK TRANSACTION SYSTEM

* **Level 1 – Database Design:** Minimal 5 tabel dengan PK, FK, Unique Key, dan tipe data sesuai.
* **Level 2 – REST API Development:** Minimal 4 HTTP method menggunakan PDO dan prepared statement.
* **Level 3 – Flutter CRUD Integration:** Seluruh operasi data permanen melalui Flutter.
* **Level 4 – Transaction Processing:** Multi-item transaksi dengan perhitungan ulang subtotal di backend.
* **Level 5 – Payment Processing:** Mendukung Lunas, DP, Bayar Nanti, diskon, validasi, dan kembalian.
* **Level 6 – Data Consistency:** Menggunakan database transaction (`beginTransaction`, `commit`, `rollBack`).
* **Level 7 – Transaction History:** Menampilkan riwayat transaksi dan fitur pembayaran tambahan hingga lunas.

---

# KUIS MINGGU 12

1. **Apa kepanjangan CRUD?**  
   A. Create, Read, Update, Delete | B. Copy, Read, Upload, Download | C. Create, Return, Update, Display | D. Control, Read, Undo, Delete
2. **HTTP Method untuk menambahkan pelanggan baru adalah...**  
   A. GET | B. POST | C. PUT | D. DELETE
3. **Apa fungsi foreign key?**  
   A. Menyimpan gambar | B. Menghasilkan JSON | C. Menjaga relasi antar tabel | D. Mengganti primary key
4. **Prepared statement digunakan untuk...**  
   A. Mendesain widget | B. Mengubah JSON | C. Membuka halaman Flutter | D. Menjalankan SQL dengan parameter terpisah
5. **Method yang digunakan untuk membatalkan perubahan dalam database transaction adalah...**  
   A. `commit()` | B. `rollBack()` | C. `execute()` | D. `prepare()`
6. **Tagihan Rp43.000, diskon Rp3.000, dan DP Rp20.000. Berapa sisa tagihan?**  
   A. Rp17.000 | B. Rp23.000 | C. Rp20.000 | D. Rp40.000
7. **Mengapa harga disimpan pada `transaksi_detail`?**  
   A. Agar harga historis tetap sesuai ketika tarif master berubah | B. Agar tidak perlu database | C. Agar semua harga menjadi sama | D. Agar transaksi dapat dihapus
8. **HTTP 201 menunjukkan...**  
   A. Resource tidak ditemukan | B. Validasi gagal | C. Akses ditolak | D. Resource berhasil dibuat
9. **Mengapa backend perlu menghitung ulang subtotal?**  
   A. Agar Flutter tidak menggunakan widget | B. Agar nominal dari client tidak langsung dipercaya | C. Agar database tidak membutuhkan tabel | D. Agar seluruh harga menjadi nol
10. **Di mana data pelanggan SmartLaundry disimpan permanen pada Modul 12?**  
    A. `TextEditingController` | B. List pada widget | C. Database MySQL | D. Method `build()`

### Pertanyaan Diskusi
1. Apa perbedaan penyimpanan menggunakan Provider dan MySQL?
2. Mengapa Flutter tidak terhubung langsung ke database MySQL?
3. Apa fungsi REST API dalam arsitektur SmartLaundry?
4. Apa perbedaan HTTP POST dan PUT?
5. Apa manfaat prepared statement?
6. Mengapa transaksi laundry menggunakan tabel master dan detail?
7. Mengapa pembayaran disimpan pada tabel terpisah?
8. Apa yang terjadi apabila transaksi berhasil disimpan tetapi detail transaksi gagal?
9. Apa perbedaan commit dan rollback?
10. Mengapa harga layanan perlu disimpan kembali pada detail transaksi?
11. Mengapa backend perlu melakukan validasi meskipun Flutter telah melakukan validasi?
12. Bagaimana cara mencegah nomor WhatsApp pelanggan duplikat?
13. Apa perbedaan hard delete dan soft delete?
14. Bagaimana cara menentukan status pembayaran suatu transaksi?
15. Bagaimana mencegah transaksi tersimpan dua kali?

---

# RANGKUMAN MINGGU 12

| Konsep | Fungsi |
| :--- | :--- |
| **Client-server** | Komunikasi aplikasi dengan server |
| **Three-tier architecture** | Pemisahan UI, business logic, dan database |
| **CRUD** | Create, Read, Update, Delete |
| **MySQL** | Penyimpanan data permanen |
| **Primary Key** | Identitas unik data |
| **Foreign Key** | Relasi antar tabel |
| **PDO** | Akses database melalui PHP |
| **Prepared Statement** | Menjalankan SQL dengan parameter terpisah |
| **HTTP GET / POST / PUT / DELETE** | Mengambil, menambah, memperbarui, menghapus resource |
| **Database Transaction** | Menjaga konsistensi beberapa operasi SQL (`commit` / `rollBack`) |
| **Master-detail** | Struktur transaksi utama dan rincian |
| **Soft Delete** | Menonaktifkan data tanpa menghapus fisik |
| **Provider** | Mengelola state Flutter |
| **Server-side Validation** | Memastikan request sesuai aturan backend |

# REFERENSI

1. Flutter Team. (n.d.). *Flutter Networking Cookbook*. https://docs.flutter.dev/cookbook/networking
2. Flutter Team. (n.d.). *Send Data to the Internet*. https://docs.flutter.dev/cookbook/networking/send-data
3. Flutter Team. (n.d.). *Update Data over the Internet*. https://docs.flutter.dev/cookbook/networking/update-data
4. Flutter Team. (n.d.). *Delete Data on the Internet*. https://docs.flutter.dev/cookbook/networking/delete-data
5. PHP Documentation Group. (n.d.). *PHP Data Objects (PDO)*. https://www.php.net/manual/en/book.pdo.php
6. PHP Documentation Group. (n.d.). *Prepared Statements and Stored Procedures*. https://www.php.net/manual/en/pdo.prepared-statements.php
7. PHP Documentation Group. (n.d.). *Transactions and Auto-commit*. https://www.php.net/manual/en/pdo.transactions.php
8. Oracle. (n.d.). *MySQL 8.4 Reference Manual*. https://dev.mysql.com/doc/refman/8.4/en/
9. Oracle. (n.d.). *START TRANSACTION, COMMIT, and ROLLBACK Statements*. https://dev.mysql.com/doc/refman/8.4/en/commit.html
10. Dart Team. (n.d.). *Dart HTTP Package*. https://pub.dev/packages/http
11. *Provider — Flutter Package*. https://pub.dev/packages/provider
12. Windmill, E. (2020). *Flutter in Action*. Manning Publications.
13. Napoli, M. L. (2020). *Beginning Flutter: A Hands On Guide to App Development*. Wiley.