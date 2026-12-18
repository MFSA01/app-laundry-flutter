# MODUL PEMBELAJARAN 11: ASYNCHRONOUS PROGRAMMING DAN REST API PADA FLUTTER

**Mata Kuliah:** Bahasa Pemrograman II (S1 SI)  
**Dosen Pengampu:** Stevi Ema Wijayanti  
**Tanggal:** 23 November 2026  

---

## FLUTTER DAN DART
### Implementasi Project SmartLaundry - Integrasi Data Pelanggan dan Layanan

Modul 11 merupakan kelanjutan dari Modul 10 yang membahas *State Management* menggunakan `setState()`, `ChangeNotifier`, dan `Provider` dalam pengelolaan transaksi laundry.

Pada modul sebelumnya, seluruh data pelanggan dan layanan masih menggunakan *dummy data* yang dituliskan langsung dalam *source code* Flutter. Pada modul ini, mahasiswa mulai mempelajari bagaimana aplikasi Flutter berkomunikasi dengan server untuk memperoleh data secara dinamis melalui **REST API**.

Praktikum difokuskan pada pengambilan data pelanggan dan layanan SmartLaundry dari API, pengolahan JSON, penanganan proses *loading*, penanganan kesalahan koneksi, serta integrasi data API dengan halaman yang telah dibuat pada modul sebelumnya.

---

## A. CAPAIAN PEMBELAJARAN

Setelah mengikuti pembelajaran, mahasiswa mampu:
1. Menjelaskan perbedaan *synchronous* dan *asynchronous programming*.
2. Memahami konsep `Future` dan `Stream` pada Dart.
3. Menggunakan `async` dan `await`.
4. Menangani *exception* menggunakan `try`, `catch`, dan `finally`.
5. Menjelaskan konsep API dan REST API.
6. Memahami *HTTP Method*, *endpoint*, *request*, *response*, dan *status code*.
7. Memahami struktur data JSON.
8. Menggunakan package `http` pada Flutter.
9. Mengonversi JSON menjadi object Dart menggunakan `fromJson()`.
10. Menampilkan data API menggunakan `FutureBuilder`.
11. Mengimplementasikan *loading*, *success*, *empty*, dan *error state*.
12. Mengintegrasikan REST API dengan project SmartLaundry.

---

## B. TARGET PENGEMBANGAN PROJECT

### Perubahan Utama dari Modul Sebelumnya

| Komponen | Modul 10 | Modul 11 |
| :--- | :--- | :--- |
| **Data pelanggan** | Dummy List | REST API |
| **Data layanan** | Hardcoded | REST API |
| **Harga laundry** | Ditulis dalam kode | Diperoleh dari server |
| **Model data** | Constructor | Constructor dan `fromJson()` |
| **Pengambilan data** | Langsung | Asynchronous |
| **Loading indicator** | Belum diperlukan | Diimplementasikan |
| **Error handling** | Sederhana | Exception dan HTTP status |
| **State Management** | Provider transaksi | Provider transaksi dan data API |
| **Penyimpanan transaksi** | Memori | Masih dalam memori |

> **Catatan:** Pada Modul 11, fokus utama adalah operasi **HTTP GET**. Pembuatan backend dengan database MySQL serta operasi tambah, ubah, dan hapus data akan dibahas lebih mendalam pada Modul 12.

---

# BAGIAN 1: PERTEMUAN 21 – TEORI

## 1. SYNCHRONOUS DAN ASYNCHRONOUS PROGRAMMING

### Synchronous Programming
*Synchronous programming* merupakan pendekatan pemrograman ketika instruksi dijalankan secara berurutan. Instruksi berikutnya baru dijalankan setelah instruksi sebelumnya selesai.

**Contoh:**
```dart
void main() {
  print('Mulai program');
  print('Mengambil data pelanggan');
  print('Menampilkan data pelanggan');
  print('Program selesai');
}
```

**Output:**
```text
Mulai program
Mengambil data pelanggan
Menampilkan data pelanggan
Program selesai
```

Permasalahan dapat muncul apabila suatu operasi membutuhkan waktu lama dan memblokir eksekusi program, misalnya pengolahan data yang sangat besar.

### Asynchronous Programming
*Asynchronous programming* memungkinkan program menangani operasi yang membutuhkan waktu tanpa harus memblokir seluruh proses aplikasi selama menunggu hasil.

**Contohnya pada SmartLaundry:**
* Mengambil data pelanggan dari server.
* Mengambil tarif laundry.
* Mengirim transaksi ke server.
* Mengunduh laporan keuangan.
* Memproses autentikasi pengguna.
* Mengambil informasi status pembayaran.

Dart menyediakan `Future`, `Stream`, `async`, dan `await` untuk mendukung *asynchronous programming*.

### Analogi Kehidupan Sehari-hari
Bayangkan seorang staff laundry menerima pesanan pelanggan:
* **Synchronous:** Staff menunggu satu mesin cuci selesai selama 30 menit sebelum melayani pelanggan berikutnya.
* **Asynchronous:** Staff memasukkan pakaian ke mesin cuci, kemudian sambil menunggu dapat mencatat transaksi pelanggan lain. Ketika mesin cuci selesai, staff kembali menangani pakaian tersebut.

Konsep yang sama digunakan ketika Flutter menunggu respons dari server.

| Synchronous | Asynchronous |
| :--- | :--- |
| Proses berjalan secara berurutan | Dapat menangani operasi lain ketika menunggu |
| Operasi yang memblokir dapat menghambat UI | Cocok untuk operasi I/O dan jaringan |
| Relatif sederhana | Memerlukan pengelolaan hasil dan error |
| Perhitungan sederhana | HTTP request dan akses file |

> **Perhatian:** Perlu dipahami bahwa `async` tidak otomatis menjalankan kode pada *thread* atau *isolate* baru. Operasi komputasi berat yang berjalan pada *isolate* utama tetap dapat menghambat antarmuka.

---

## 2. FUTURE PADA DART

`Future` merupakan object yang merepresentasikan hasil operasi asynchronous yang akan tersedia kemudian. Sebuah `Future` dapat berada dalam tiga kondisi:
1. **Uncompleted** (belum selesai)
2. **Completed with value** (selesai dengan nilai)
3. **Completed with error** (selesai dengan error)

**Contoh Future:**
```dart
Future<String> ambilDataPelanggan() {
  return Future.delayed(
    const Duration(seconds: 3),
    () => 'Data pelanggan berhasil diperoleh',
  );
}
```

Deklarasi `Future<String>` berarti function tersebut menghasilkan sebuah `Future` yang nantinya akan selesai dengan nilai bertipe `String` atau error.

**Contoh tipe Future lainnya:**

| Return Type | Keterangan |
| :--- | :--- |
| `Future<String>` | Menghasilkan teks |
| `Future<int>` | Menghasilkan bilangan bulat |
| `Future<bool>` | Menghasilkan nilai boolean |
| `Future<List<Pelanggan>>` | Menghasilkan daftar pelanggan |
| `Future<Layanan>` | Menghasilkan object layanan |
| `Future<void>` | Tidak menghasilkan nilai yang digunakan pemanggil |

---

## 3. KEYWORD `async` DAN `await`

### `async`
Keyword `async` digunakan untuk mendeklarasikan function asynchronous.
```dart
Future<String> ambilPelanggan() async {
  return 'Nadia Putri';
}
```

### `await`
Keyword `await` digunakan untuk menunggu penyelesaian sebuah operasi asynchronous.
```dart
Future<void> main() async {
  String pelanggan = await ambilPelanggan();
  print(pelanggan);
}
```

### Contoh Lengkap
```dart
Future<String> ambilData() async {
  await Future.delayed(
    const Duration(seconds: 3),
  );
  return 'Data laundry berhasil diambil';
}

Future<void> main() async {
  print('Mulai mengambil data');
  final hasil = await ambilData();
  print(hasil);
  print('Program selesai');
}
```

**Output:**
```text
Mulai mengambil data
Data laundry berhasil diambil
Program selesai
```
Terdapat jeda sekitar tiga detik sebelum hasil ditampilkan. Ketika function mencapai `await`, eksekusi function tersebut ditangguhkan sampai hasil tersedia, sementara Dart dapat menangani event lain.

### Penggunaan Tanpa `await`
```dart
Future<String> ambilData() async {
  return 'SmartLaundry';
}

void main() {
  final hasil = ambilData();
  print(hasil);
}
```
Variabel `hasil` berisi object `Future<String>`, bukan langsung nilai teks `SmartLaundry`. Agar memperoleh nilainya, gunakan `await`:
```dart
Future<void> main() async {
  final hasil = await ambilData();
  print(hasil);
}
```

### Future dengan `then()`
Selain `async` dan `await`, `Future` dapat ditangani menggunakan method `then()`.
```dart
void main() {
  ambilDataPelanggan().then((hasil) {
    print(hasil);
  });
}
```

**Perbandingan:**
```dart
// Menggunakan then()
ambilData().then((hasil) {
  print(hasil);
});

// Menggunakan async dan await
final hasil = await ambilData();
print(hasil);
```
Pada praktikum SmartLaundry, kita lebih banyak menggunakan `async` dan `await` karena alur kode lebih mudah dipahami.

### `Future.wait()`
Apabila beberapa operasi asynchronous tidak saling bergantung, operasi tersebut dapat dimulai bersama dan hasilnya ditunggu menggunakan `Future.wait()`.

```dart
Future<void> ambilDashboard() async {
  await Future.wait([
    ambilDataPelanggan(),
    ambilDataLayanan(),
    ambilDataTransaksi(),
  ]);
  print('Seluruh data selesai diambil');
}
```
* **Dijalankan berurutan:** Pelanggan + Layanan + Transaksi (misal total 7 detik).
* **Menggunakan `Future.wait()`:** Pelanggan, Layanan, dan Transaksi berjalan bersamaan (misal selesai dalam 3 detik).

> Waktu tersebut hanya ilustrasi ideal. Durasi sebenarnya bergantung pada jaringan, server, dan karakteristik masing-masing operasi.

---

## 4. STREAM PADA DART

Berbeda dengan `Future` yang menghasilkan satu penyelesaian, `Stream` dapat memberikan beberapa event atau nilai secara berurutan selama periode tertentu.

**Contoh:**
```dart
Stream<int> hitungMundur() async* {
  for (int i = 5; i >= 1; i--) {
    await Future.delayed(
      const Duration(seconds: 1),
    );
    yield i;
  }
}

Future<void> main() async {
  await for (final angka in hitungMundur()) {
    print(angka);
  }
  print('Selesai');
}
```

**Output:**
```text
5
4
3
2
1
Selesai
```

### Perbandingan Future dan Stream

| Future | Stream |
| :--- | :--- |
| Satu penyelesaian operasi | Beberapa event dari waktu ke waktu |
| Menggunakan `async` | Dapat menggunakan `async*` |
| Menggunakan `return` | Dapat menggunakan `yield` |
| Dapat ditunggu dengan `await` | Dapat dibaca dengan `await for` |
| `FutureBuilder` | `StreamBuilder` |
| Contoh: mengambil daftar pelanggan | Contoh: menerima perubahan status transaksi secara *real-time* |

Pada Modul 11, `Stream` diperkenalkan sebagai konsep dasar. Praktikum utama menggunakan `Future` dan REST API.

---

## 5. EXCEPTION HANDLING

*Exception* merupakan kondisi ketika suatu proses tidak dapat diselesaikan secara normal.

**Contoh pada SmartLaundry:**

| Kondisi | Permasalahan |
| :--- | :--- |
| Internet terputus | Gagal terhubung ke server |
| Server tidak aktif | Koneksi gagal |
| Endpoint tidak ditemukan | HTTP 404 |
| Server mengalami kesalahan | HTTP 500 |
| JSON tidak sesuai format | Gagal mengolah data |
| Server terlalu lama merespons | Timeout |

### `try` dan `catch`
```dart
try {
  final hasil = await ambilDataPelanggan();
  print(hasil);
} catch (e) {
  print('Terjadi kesalahan: $e');
}
```

### `finally`
Blok `finally` dijalankan setelah blok `try` dan penanganan `catch`, baik operasi berhasil maupun gagal.
```dart
try {
  print('Mengambil data pelanggan');
  await ambilDataPelanggan();
} catch (e) {
  print('Gagal mengambil data');
} finally {
  print('Proses selesai');
}
```

### `throw`
Digunakan untuk melempar exception ketika kondisi tidak sesuai.
```dart
if (statusCode != 200) {
  throw Exception('Gagal mengambil data pelanggan');
}
```

### Implementasi dengan Loading State
```dart
bool isLoading = false;

Future<void> loadData() async {
  setState(() {
    isLoading = true;
  });

  try {
    await ambilDataPelanggan();
  } catch (e) {
    debugPrint('Gagal mengambil data: $e');
  } finally {
    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }
}
```

---

## 6. API DAN REST API

### Pengertian API
**API** (*Application Programming Interface*) adalah antarmuka yang memungkinkan suatu aplikasi berkomunikasi dengan sistem atau aplikasi lain.

Dalam SmartLaundry, aplikasi Flutter membutuhkan data pelanggan yang tersimpan pada server. Aplikasi Flutter tidak harus mengetahui secara langsung bagaimana data disimpan dalam database; Flutter cukup mengirimkan *request* kepada API, lalu Backend Server melakukan *query* ke MySQL Database dan mengembalikan *response* JSON ke Flutter.

### Pengertian REST API
**REST** (*Representational State Transfer*) adalah gaya arsitektur untuk membangun sistem yang berkomunikasi melalui representasi *resource*. REST API pada aplikasi web umumnya memanfaatkan protokol HTTP untuk melakukan komunikasi *client-server*.

**Contoh resource SmartLaundry:**
* `/api/pelanggan`
* `/api/layanan`
* `/api/transaksi`
* `/api/pembayaran`
* `/api/stok`
* `/api/pengguna`

### HTTP Method
HTTP Method menentukan jenis operasi yang diminta oleh client kepada server.

| HTTP Method | Fungsi Umum | Contoh SmartLaundry |
| :--- | :--- | :--- |
| **GET** | Mengambil data | Menampilkan daftar pelanggan |
| **POST** | Membuat data baru | Menambah pelanggan |
| **PUT** | Mengganti representasi resource | Memperbarui data pelanggan |
| **PATCH** | Memperbarui sebagian data | Mengubah status laundry |
| **DELETE** | Menghapus resource | Menghapus data pelanggan |

**Contoh rancangan endpoint SmartLaundry:**

| Method | Endpoint | Keterangan |
| :--- | :--- | :--- |
| `GET` | `/api/pelanggan` | Daftar pelanggan |
| `GET` | `/api/pelanggan/P001` | Detail pelanggan |
| `POST` | `/api/pelanggan` | Tambah pelanggan |
| `PUT` | `/api/pelanggan/P001` | Ubah pelanggan |
| `DELETE` | `/api/pelanggan/P001` | Hapus pelanggan |
| `GET` | `/api/layanan` | Daftar layanan |
| `POST` | `/api/transaksi` | Simpan transaksi |
| `GET` | `/api/transaksi` | Riwayat transaksi |

### Endpoint dan URL
Endpoint merupakan alamat yang digunakan untuk mengakses resource tertentu pada API.

Contoh URL simulasi: `https://api.example.com/api/pelanggan`

| Komponen | Nilai |
| :--- | :--- |
| **Protocol** | `https://` |
| **Host** | `api.example.com` |
| **Path** | `/api/pelanggan` |

### HTTP Request dan Response

**HTTP Request:** Permintaan yang dikirimkan oleh client kepada server.
```http
GET /api/pelanggan HTTP/1.1
Host: api.example.com
Accept: application/json
```

| Komponen | Fungsi |
| :--- | :--- |
| **Method** | Menentukan operasi |
| **URL** | Menentukan resource tujuan |
| **Header** | Informasi tambahan request |
| **Query Parameter** | Parameter pencarian, filter, pagination (contoh: `/api/pelanggan?search=nadia`) |
| **Body** | Data yang dikirim, misalnya pada POST |

**HTTP Response:** Hasil yang dikirimkan server kepada client.
```http
HTTP/1.1 200 OK
Content-Type: application/json
```
Response body:
```json
{
  "success": true,
  "message": "Data berhasil diperoleh",
  "data": []
}
```

### HTTP Status Code

| Status Code | Keterangan |
| :--- | :--- |
| **200** | OK – request berhasil |
| **201** | Created – resource berhasil dibuat |
| **204** | No Content – berhasil tanpa response body |
| **400** | Bad Request |
| **401** | Unauthorized – autentikasi diperlukan atau tidak valid |
| **403** | Forbidden – akses ditolak |
| **404** | Not Found |
| **422** | Unprocessable Content |
| **429** | Too Many Requests |
| **500** | Internal Server Error |
| **503** | Service Unavailable |

**Kategori Status Code:**
* **1xx (Informational):** Informasi proses request
* **2xx (Success):** Request berhasil
* **3xx (Redirection):** Pengalihan atau instruksi lanjutan
* **4xx (Client Error):** Permasalahan pada request client
* **5xx (Server Error):** Permasalahan pada server

---

## 7. JSON (JavaScript Object Notation)

JSON adalah format pertukaran data berbasis teks yang mudah dibaca dan dapat diproses oleh berbagai bahasa pemrograman.

### 1. JSON Object
```json
{
  "id": "P001",
  "nama": "Nadia Putri",
  "nomor_whatsapp": "081200001234",
  "alamat": "Jl. Melati No. 10"
}
```
Dalam Dart, direpresentasikan sebagai `Map<String, dynamic>`.

### 2. JSON Array
```json
[
  {
    "id": "P001",
    "nama": "Nadia Putri"
  },
  {
    "id": "P002",
    "nama": "Budi Santoso"
  }
]
```
Dalam Dart, dapat dikonversi menjadi `List<Pelanggan>`.

### 3. Tipe Data JSON

| JSON | Dart | Contoh |
| :--- | :--- | :--- |
| String | `String` | `"SmartLaundry"` |
| Number | `int` / `double` | `8000`, `3.5` |
| Boolean | `bool` | `true` |
| Null | Nullable type | `null` |
| Object | `Map` | `{"nama": "Nadia"}` |
| Array | `List` | `[1, 2, 3]` |

### JSON Decode dan JSON Encode
Dart menyediakan library `import 'dart:convert';`.

**1. `jsonDecode()`** (teks JSON $\rightarrow$ struktur data Dart):
```dart
import 'dart:convert';

void main() {
  String jsonData = '''
  {
    "nama": "Nadia Putri",
    "telepon": "081200001234"
  }
  ''';

  final data = jsonDecode(jsonData);
  print(data['nama']);
  print(data['telepon']);
}
```

**2. `jsonEncode()`** (struktur data Dart $\rightarrow$ teks JSON):
```dart
import 'dart:convert';

void main() {
  Map<String, dynamic> pelanggan = {
    'nama': 'Nadia Putri',
    'nomor_whatsapp': '081200001234',
  };

  String hasil = jsonEncode(pelanggan);
  print(hasil);
}
```

---

## 8. MODEL DATA, `fromJson()`, DAN FACTORY CONSTRUCTOR

Alur konversi data:  
**JSON dari server** $\rightarrow$ `jsonDecode()` $\rightarrow$ **Map** $\rightarrow$ `Pelanggan.fromJson()` $\rightarrow$ **Object Pelanggan**

```dart
class Pelanggan {
  final String id;
  final String nama;

  const Pelanggan({
    required this.id,
    required this.nama,
  });

  factory Pelanggan.fromJson(Map<String, dynamic> json) {
    return Pelanggan(
      id: json['id'] as String,
      nama: json['nama'] as String,
    );
  }
}
```

**Penggunaan:**
```dart
final json = {
  'id': 'P001',
  'nama': 'Nadia Putri',
};

final pelanggan = Pelanggan.fromJson(json);
print(pelanggan.nama);
```

*Factory constructor* cocok digunakan untuk:
* Mengonversi JSON menjadi object.
* Melakukan penyesuaian format data.
* Menentukan nilai awal berdasarkan kondisi.
* Memilih object yang akan dikembalikan.

---

# BAGIAN 2: PERTEMUAN 22 – PRAKTIKUM

## PRAKTIKUM 1 – PERSIAPAN PROJECT

Lanjutkan project SmartLaundry dari Modul 10. Tambahkan package `http` melalui terminal Visual Studio Code:
```bash
flutter pub add http
```

**Struktur project yang dikembangkan:**
```text
lib/
├── main.dart
├── config/
│   └── api_config.dart             [BARU]
├── models/
│   ├── pelanggan.dart              [UPDATE]
│   ├── layanan.dart                [UPDATE]
│   └── item_laundry.dart
├── services/
│   ├── api_service.dart            [BARU]
│   ├── customer_service.dart       [BARU]
│   └── laundry_service.dart        [BARU]
├── providers/
│   ├── transaction_provider.dart
│   ├── customer_provider.dart      [BARU]
│   └── service_provider.dart       [BARU]
├── screens/
│   ├── customer_screen.dart        [UPDATE]
│   ├── add_customer_screen.dart
│   ├── add_service_screen.dart     [UPDATE]
│   ├── transaction_screen.dart
│   └── payment_preview_screen.dart
├── widgets/
│   ├── customer_card.dart
│   ├── laundry_item_card.dart
│   └── api_error_widget.dart       [BARU]
├── utils/
└── theme/
```
Tujuan penambahan folder `services` adalah memisahkan proses komunikasi API dari antarmuka aplikasi.

---

## PRAKTIKUM 2 – MENYIAPKAN MOCK REST API

Buat folder `smartlaundry_api/` pada komputer berisi `pelanggan.php` dan `layanan.php`.

### 1. Endpoint Pelanggan (`pelanggan.php`)
```php
<?php
header('Content-Type: application/json; charset=utf-8');

$data = [
    [
        'id' => 'P001',
        'nama' => 'Nadia Putri',
        'nomor_whatsapp' => '081200001234',
        'alamat' => 'Jl. Melati No. 10'
    ],
    [
        'id' => 'P002',
        'nama' => 'Budi Santoso',
        'nomor_whatsapp' => '081322224567',
        'alamat' => null
    ],
    [
        'id' => 'P003',
        'nama' => 'Siti Amelia',
        'nomor_whatsapp' => '081377778888',
        'alamat' => 'Jl. Mawar No. 5'
    ],
    [
        'id' => 'UMUM',
        'nama' => 'Pelanggan Umum',
        'nomor_whatsapp' => '',
        'alamat' => null
    ]
];

echo json_encode([
    'success' => true,
    'message' => 'Data pelanggan berhasil diperoleh',
    'data' => $data
]);
```

### 2. Endpoint Layanan (`layanan.php`)
```php
<?php
header('Content-Type: application/json; charset=utf-8');

$data = [
    [
        'id' => 'L001',
        'nama' => 'Cuci Setrika',
        'satuan' => 'kg',
        'harga_reguler' => 8000,
        'harga_express' => 12000
    ],
    [
        'id' => 'L002',
        'nama' => 'Cuci Kering',
        'satuan' => 'kg',
        'harga_reguler' => 6000,
        'harga_express' => 9000
    ],
    [
        'id' => 'L003',
        'nama' => 'Setrika Saja',
        'satuan' => 'kg',
        'harga_reguler' => 5000,
        'harga_express' => 8000
    ],
    [
        'id' => 'L004',
        'nama' => 'Bedcover',
        'satuan' => 'pcs',
        'harga_reguler' => 25000,
        'harga_express' => 35000
    ]
];

echo json_encode([
    'success' => true,
    'message' => 'Data layanan berhasil diperoleh',
    'data' => $data
]);
```

### 3. Menjalankan Server PHP
Masuk ke folder `smartlaundry_api`, kemudian jalankan:
```bash
php -S 0.0.0.0:8000
```
Uji pada browser:
* `http://localhost:8000/pelanggan.php`
* `http://localhost:8000/layanan.php`

---

## PRAKTIKUM 3 – PENGUJIAN API MENGGUNAKAN POSTMAN

Langkah pengujian:
1. Buka Postman.
2. Buat HTTP Request baru.
3. Pilih method **GET**.
4. Masukkan URL API pelanggan (`http://localhost:8000/pelanggan.php`).
5. Tekan tombol **Send**.
6. Periksa HTTP Status Code (`200 OK`).
7. Periksa response body JSON.

---

## PRAKTIKUM 4 – KONFIGURASI AKSES API

Buat file `lib/config/api_config.dart`:
```dart
class ApiConfig {
  static const String baseUrl = 'http://10.0.2.2:8000';

  static const String pelanggan = '$baseUrl/pelanggan.php';
  static const String layanan = '$baseUrl/layanan.php';
}
```

**Penyesuaian alamat server sesuai perangkat:**

| Perangkat Pengujian | Alamat Server PHP Lokal |
| :--- | :--- |
| Browser/Postman pada PC server | `localhost:8000` |
| Android Emulator bawaan Android SDK | `10.0.2.2:8000` |
| HP Android fisik | IP LAN komputer server (misal: `192.168.1.10:8000`) |
| Hosting | Domain HTTPS server |

### Konfigurasi Android
Tambahkan izin internet pada `android/app/src/main/AndroidManifest.xml` jika belum ada:
```xml
<uses-permission android:name="android.permission.INTERNET" />
```

Untuk pengujian HTTP lokal (khusus debug), tambahkan pada `android/app/src/debug/AndroidManifest.xml`:
```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <application android:usesCleartextTraffic="true" />
</manifest>
```

---

## PRAKTIKUM 5 – MEMPERBARUI MODEL PELANGGAN

Ubah file `lib/models/pelanggan.dart`:
```dart
class Pelanggan {
  final String id;
  final String nama;
  final String nomorWhatsApp;
  final String? alamat;

  const Pelanggan({
    required this.id,
    required this.nama,
    required this.nomorWhatsApp,
    this.alamat,
  });

  String get kontak {
    return nomorWhatsApp.isEmpty
        ? 'Tanpa nomor WhatsApp'
        : nomorWhatsApp;
  }

  factory Pelanggan.fromJson(Map<String, dynamic> json) {
    return Pelanggan(
      id: json['id'].toString(),
      nama: json['nama'] as String,
      nomorWhatsApp: json['nomor_whatsapp'] as String? ?? '',
      alamat: json['alamat'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'nomor_whatsapp': nomorWhatsApp,
      'alamat': alamat,
    };
  }
}
```

---

## PRAKTIKUM 6 – MEMPERBARUI MODEL LAYANAN

Ubah file `lib/models/layanan.dart`:
```dart
class Layanan {
  final String id;
  final String nama;
  final String satuan;
  final int hargaReguler;
  final int hargaExpress;

  const Layanan({
    required this.id,
    required this.nama,
    required this.satuan,
    required this.hargaReguler,
    required this.hargaExpress,
  });

  int getHarga(String durasi) {
    return durasi == 'Express' ? hargaExpress : hargaReguler;
  }

  factory Layanan.fromJson(Map<String, dynamic> json) {
    return Layanan(
      id: json['id'].toString(),
      nama: json['nama'] as String,
      satuan: json['satuan'] as String,
      hargaReguler: int.parse(json['harga_reguler'].toString()),
      hargaExpress: int.parse(json['harga_express'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'satuan': satuan,
      'harga_reguler': hargaReguler,
      'harga_express': hargaExpress,
    };
  }
}
```

---

## PRAKTIKUM 7 – MEMBUAT API SERVICE

Buat file `lib/services/api_service.dart`:
```dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static Future<List<dynamic>> getList(String url) async {
    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Accept': 'application/json',
      },
    ).timeout(
      const Duration(seconds: 15),
    );

    if (response.statusCode != 200) {
      throw Exception('HTTP Error: ${response.statusCode}');
    }

    final result = jsonDecode(utf8.decode(response.bodyBytes));

    if (result is! Map<String, dynamic>) {
      throw const FormatException('Format response tidak valid');
    }

    if (result['success'] != true) {
      throw Exception(result['message'] ?? 'Gagal mengambil data');
    }

    final data = result['data'];

    if (data is! List) {
      throw const FormatException('Data API harus berbentuk List');
    }

    return data;
  }
}
```

---

## PRAKTIKUM 8 – MEMBUAT CUSTOMER SERVICE

Buat file `lib/services/customer_service.dart`:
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
}
```

**Alur pengambilan data:**  
`CustomerService` $\rightarrow$ `ApiService` $\rightarrow$ `HTTP GET pelanggan.php` $\rightarrow$ `JSON Response` $\rightarrow$ `jsonDecode` $\rightarrow$ `Pelanggan.fromJson` $\rightarrow$ `List<Pelanggan>`

---

## PRAKTIKUM 9 – MEMBUAT LAUNDRY SERVICE

Buat file `lib/services/laundry_service.dart`:
```dart
import '../config/api_config.dart';
import '../models/layanan.dart';
import 'api_service.dart';

class LaundryService {
  Future<List<Layanan>> getLayanan() async {
    final data = await ApiService.getList(ApiConfig.layanan);

    return data.map((item) {
      return Layanan.fromJson(item as Map<String, dynamic>);
    }).toList();
  }
}
```

---

## PRAKTIKUM 10 – IMPLEMENTASI FUTURE BUILDER

`FutureBuilder` adalah widget Flutter untuk membangun tampilan berdasarkan kondisi `Future` (*Loading*, *Success*, *Empty*, *Error*).

Buat file `lib/screens/customer_api_demo_screen.dart`:
```dart
import 'package:flutter/material.dart';
import '../models/pelanggan.dart';
import '../services/customer_service.dart';

class CustomerApiDemoScreen extends StatefulWidget {
  const CustomerApiDemoScreen({super.key});

  @override
  State<CustomerApiDemoScreen> createState() => _CustomerApiDemoScreenState();
}

class _CustomerApiDemoScreenState extends State<CustomerApiDemoScreen> {
  final service = CustomerService();
  late Future<List<Pelanggan>> futurePelanggan;

  @override
  void initState() {
    super.initState();
    futurePelanggan = service.getPelanggan();
  }

  void refreshData() {
    setState(() {
      futurePelanggan = service.getPelanggan();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Pelanggan'),
        actions: [
          IconButton(
            onPressed: refreshData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Pelanggan>>(
        future: futurePelanggan,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.wifi_off, size: 60),
                  const Text('Gagal mengambil data'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: refreshData,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          final pelanggan = snapshot.data ?? [];

          if (pelanggan.isEmpty) {
            return const Center(
              child: Text('Belum ada data pelanggan'),
            );
          }

          return ListView.builder(
            itemCount: pelanggan.length,
            itemBuilder: (context, index) {
              final item = pelanggan[index];
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(item.nama),
                subtitle: Text(item.kontak),
              );
            },
          );
        },
      ),
    );
  }
}
```

> **Mengapa `Future` diletakkan di `initState()`?**  
> Agar `Future` tidak dibuat kembali setiap kali method `build()` dijalankan, yang dapat memicu request jaringan berulang saat terjadi *rebuild*.

---

## ARSITEKTUR SMARTLAUNDRY

| Layer | Tanggung Jawab |
| :--- | :--- |
| **Screen** | Menampilkan antarmuka (`CustomerScreen`, `AddServiceScreen`) |
| **Provider** | Mengelola state dan perubahan data (`Loading`, `data`, `error`, `notifyListeners()`) |
| **Service** | Menangani kebutuhan data per fitur (`CustomerService`, `LaundryService`) |
| **ApiService** | Melakukan HTTP request dan JSON decode |
| **Model** | Konversi JSON menjadi object |
| **Backend** | Menyediakan data untuk client (`pelanggan.php`, `layanan.php`) |

---

## PRAKTIKUM 11 – MEMBUAT CUSTOMER PROVIDER

Buat file `lib/providers/customer_provider.dart`:
```dart
import 'package:flutter/foundation.dart';
import '../models/pelanggan.dart';
import '../services/customer_service.dart';

class CustomerProvider extends ChangeNotifier {
  final CustomerService _service = CustomerService();

  List<Pelanggan> _pelanggan = [];
  final List<Pelanggan> _pelangganLokal = [];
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
      final data = await _service.getPelanggan();
      _pelanggan = [
        ...data,
        ..._pelangganLokal,
      ];
    } catch (e) {
      debugPrint('Customer API Error: $e');
      _errorMessage = 'Gagal mengambil data pelanggan';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Pelanggan> cariPelanggan(String keyword) {
    final pencarian = keyword.trim().toLowerCase();
    return _pelanggan.where((item) {
      return item.nama.toLowerCase().contains(pencarian) ||
          item.nomorWhatsApp.contains(pencarian);
    }).toList();
  }

  void tambahPelangganLokal(Pelanggan item) {
    _pelangganLokal.add(item);
    _pelanggan.add(item);
    notifyListeners();
  }
}
```

---

## PRAKTIKUM 12 – MEMBUAT SERVICE PROVIDER

Buat file `lib/providers/service_provider.dart`:
```dart
import 'package:flutter/foundation.dart';
import '../models/layanan.dart';
import '../services/laundry_service.dart';

class ServiceProvider extends ChangeNotifier {
  final LaundryService _service = LaundryService();

  List<Layanan> _layanan = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Layanan> get layanan => List.unmodifiable(_layanan);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadLayanan() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _layanan = await _service.getLayanan();
    } catch (e) {
      debugPrint('Laundry API Error: $e');
      _errorMessage = 'Gagal mengambil data layanan';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
```

---

## PRAKTIKUM 13 – MENDAFTARKAN MULTI PROVIDER

Ubah file `lib/main.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/transaction_provider.dart';
import 'providers/customer_provider.dart';
import 'providers/service_provider.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ChangeNotifierProvider(create: (_) => CustomerProvider()),
        ChangeNotifierProvider(create: (_) => ServiceProvider()),
      ],
      child: const SmartLaundryApp(),
    ),
  );
}

class SmartLaundryApp extends StatelessWidget {
  const SmartLaundryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SmartLaundry',
      theme: AppTheme.lightTheme,
      home: const WelcomeScreen(),
    );
  }
}
```

---

## PRAKTIKUM 14 – MEMBUAT REUSABLE ERROR WIDGET

Buat file `lib/widgets/api_error_widget.dart`:
```dart
import 'package:flutter/material.dart';

class ApiErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ApiErrorWidget({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Periksa koneksi internet atau server',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## PRAKTIKUM 15 – MENGINTEGRASIKAN API PADA CUSTOMER SCREEN

Ubah file `lib/screens/customer_screen.dart`:
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pelanggan.dart';
import '../providers/customer_provider.dart';
import '../widgets/customer_card.dart';
import '../widgets/api_error_widget.dart';
import 'add_customer_screen.dart';

class CustomerScreen extends StatefulWidget {
  const CustomerScreen({super.key});

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  String keyword = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<CustomerProvider>().loadPelanggan();
    });
  }

  Future<void> tambahPelanggan() async {
    final hasil = await Navigator.push<Pelanggan>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddCustomerScreen(),
      ),
    );

    if (!mounted || hasil == null) return;
    context.read<CustomerProvider>().tambahPelangganLokal(hasil);
    Navigator.pop(context, hasil);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomerProvider>();
    final daftar = provider.cariPelanggan(keyword);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Pelanggan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: provider.isLoading ? null : provider.loadPelanggan,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                decoration: const InputDecoration(
                  hintText: 'Cari nama atau nomor WhatsApp',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) {
                  setState(() {
                    keyword = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              Expanded(
                child: buildContent(provider, daftar),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: tambahPelanggan,
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah Pelanggan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildContent(CustomerProvider provider, List<Pelanggan> daftar) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null) {
      return ApiErrorWidget(
        message: provider.errorMessage!,
        onRetry: provider.loadPelanggan,
      );
    }

    if (daftar.isEmpty) {
      return const Center(child: Text('Pelanggan tidak ditemukan'));
    }

    return RefreshIndicator(
      onRefresh: provider.loadPelanggan,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: daftar.length,
        itemBuilder: (context, index) {
          final pelanggan = daftar[index];
          return CustomerCard(
            pelanggan: pelanggan,
            onTap: () {
              Navigator.pop(context, pelanggan);
            },
          );
        },
      ),
    );
  }
}
```

---

## PRAKTIKUM 16 – MENGINTEGRASIKAN API PADA ADD SERVICE SCREEN

### 1. Mengubah Constructor `AddServiceScreen`
```dart
class AddServiceScreen extends StatefulWidget {
  final List<Layanan> daftarLayanan;
  final ItemLaundry? itemAwal;

  const AddServiceScreen({
    super.key,
    required this.daftarLayanan,
    this.itemAwal,
  });

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}
```

### 2. Mengubah `initState()`
```dart
@override
void initState() {
  super.initState();
  layanan = widget.itemAwal?.layanan ?? widget.daftarLayanan.first;
  durasi = widget.itemAwal?.durasi ?? 'Reguler';
  jumlah = widget.itemAwal?.jumlah ?? 1.0;
  catatanController.text = widget.itemAwal?.catatan ?? '';
}
```

### 3. Mengubah Daftar Layanan
Ubah `...daftarLayanan.map((item) {` menjadi `...widget.daftarLayanan.map((item) {`.

### 4. Mengambil Data Sebelum Membuka Halaman (`transaction_screen.dart`)
Tambahkan `import '../providers/service_provider.dart';`, lalu ubah `tambahLayanan()`:
```dart
Future<void> tambahLayanan() async {
  final serviceProvider = context.read<ServiceProvider>();
  await serviceProvider.loadLayanan();

  if (!mounted) return;

  if (serviceProvider.errorMessage != null) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(serviceProvider.errorMessage!)),
    );
    return;
  }

  if (serviceProvider.layanan.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Belum ada layanan laundry')),
    );
    return;
  }

  final item = await Navigator.push<ItemLaundry>(
    context,
    MaterialPageRoute(
      builder: (context) => AddServiceScreen(
        daftarLayanan: serviceProvider.layanan,
      ),
    ),
  );

  if (!mounted || item == null) return;
  context.read<TransactionProvider>().tambahItem(item);
}
```

### 5. Menampilkan Loading Ketika Mengambil Layanan
```dart
final serviceProvider = context.watch<ServiceProvider>();

OutlinedButton.icon(
  onPressed: serviceProvider.isLoading ? null : tambahLayanan,
  icon: serviceProvider.isLoading
      ? const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        )
      : const Icon(Icons.add),
  label: Text(
    serviceProvider.isLoading ? 'Mengambil layanan...' : 'Tambah Layanan',
  ),
)
```

### 6. Menyesuaikan Function `editItem()`
```dart
Future<void> editItem(ItemLaundry item) async {
  final provider = context.read<ServiceProvider>();
  await provider.loadLayanan();

  if (!mounted) return;

  if (provider.errorMessage != null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Gagal mengambil layanan')),
    );
    return;
  }

  final hasil = await Navigator.push<ItemLaundry>(
    context,
    MaterialPageRoute(
      builder: (context) => AddServiceScreen(
        daftarLayanan: provider.layanan,
        itemAwal: item,
      ),
    ),
  );

  if (!mounted || hasil == null) return;
  context.read<TransactionProvider>().ubahItem(hasil);
}
```

---

## PRAKTIKUM 17 – MENYESUAIKAN NAVIGASI PELANGGAN

Hapus parameter `daftarPelanggan` dari pemanggilan `CustomerScreen`.

**Pada `DashboardScreen`:**
```dart
Future<void> transaksiBaru() async {
  final pelanggan = await Navigator.push<Pelanggan>(
    context,
    MaterialPageRoute(
      builder: (context) => const CustomerScreen(),
    ),
  );

  if (!mounted || pelanggan == null) return;

  final provider = context.read<TransactionProvider>();
  provider.reset();
  provider.pilihPelanggan(pelanggan);

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => TransactionScreen(pelanggan: pelanggan),
    ),
  );
}
```

**Pada `TransactionScreen`:**
```dart
Future<void> ubahPelanggan() async {
  final hasil = await Navigator.push<Pelanggan>(
    context,
    MaterialPageRoute(
      builder: (context) => const CustomerScreen(),
    ),
  );

  if (!mounted || hasil == null) return;
  context.read<TransactionProvider>().pilihPelanggan(hasil);
}
```

---

## TIMEOUT DAN PENANGANAN KONEKSI

```dart
import 'dart:async';

try {
  await CustomerService().getPelanggan();
} on TimeoutException {
  print('Server terlalu lama merespons');
} catch (e) {
  print('Terjadi kesalahan: $e');
}
```

| Jenis Error | Pesan kepada Pengguna |
| :--- | :--- |
| **Timeout** | Server terlalu lama merespons |
| **Network Error** | Periksa koneksi internet |
| **HTTP 404** | Layanan tidak ditemukan |
| **HTTP 500** | Server sedang mengalami gangguan |
| **Format Error** | Data server tidak sesuai format |

---

# LATIHAN

### Latihan 1: Future dan Async Await
Buat program Dart untuk mensimulasikan proses pengambilan data laundry dengan tiga function:
* `Future<String> ambilPelanggan()` – durasi 2 detik
* `Future<String> ambilLayanan()` – durasi 3 detik
* `Future<String> ambilTransaksi()` – durasi 1 detik

Jalankan ketiga function secara berurutan menggunakan `await`, kemudian bandingkan dengan `Future.wait()`.

### Latihan 2: JSON Parsing
Diberikan response JSON:
```json
{
  "success": true,
  "data": [
    { "id": "L001", "nama": "Cuci Setrika", "harga": 8000 },
    { "id": "L002", "nama": "Cuci Kering", "harga": 6000 },
    { "id": "L003", "nama": "Setrika Saja", "harga": 5000 }
  ]
}
```
Mahasiswa diminta:
1. Melakukan `jsonDecode()`.
2. Membuat model data layanan.
3. Membuat factory constructor `fromJson()`.
4. Mengonversi JSON menjadi List of Objects.
5. Menampilkan nama dan harga setiap layanan.
6. Menghitung rata-rata harga layanan.

### Latihan 3: API Riwayat Transaksi
Buat mock API `transaksi.php` dengan response:
```json
{
  "success": true,
  "data": [
    {
      "invoice": "INV-001",
      "pelanggan": "Nadia Putri",
      "total": 43000,
      "status": "Dicuci"
    },
    {
      "invoice": "INV-002",
      "pelanggan": "Budi Santoso",
      "total": 25000,
      "status": "Siap Diambil"
    }
  ]
}
```
Buat `models/transaksi.dart`, `services/transaction_service.dart`, dan `screens/transaction_list_screen.dart` menggunakan `FutureBuilder` dan `TransactionCard`.

---

# TUGAS MINGGU 18: API INTEGRATION

Buat integrasi REST API untuk final project masing-masing agar seluruh data master diperoleh melalui REST API:

| Level | Challenge | Kompetensi |
| :---: | :--- | :--- |
| **1** | Mengakses endpoint menggunakan Postman | HTTP dan REST API |
| **2** | Melakukan HTTP GET pada Dart | Future, async, await |
| **3** | Mengonversi JSON menjadi object | Model dan `fromJson` |
| **4** | Menampilkan data pada Flutter | `FutureBuilder` |
| **5** | Menangani loading, empty, error | Exception handling |
| **6** | Integrasi API dan Provider | State management |

---

# KUIS MINGGU 22

1. **Apa tujuan asynchronous programming?**
   - A. Menghapus penggunaan function
   - B. Menangani operasi yang membutuhkan waktu tanpa memblokir aplikasi selama menunggu
   - C. Menyimpan seluruh data ke database
   - D. Menggantikan seluruh widget

2. **Object Dart yang merepresentasikan hasil operasi asynchronous yang tersedia kemudian adalah...**
   - A. List
   - B. Map
   - C. Future
   - D. Widget

3. **Keyword untuk menunggu penyelesaian Future adalah...**
   - A. `await`
   - B. `yield`
   - C. `return`
   - D. `extends`

4. **HTTP Method yang digunakan untuk mengambil data adalah...**
   - A. POST
   - B. DELETE
   - C. PUT
   - D. GET

5. **HTTP Status Code 404 berarti...**
   - A. Request berhasil
   - B. Resource tidak ditemukan
   - C. Resource berhasil dibuat
   - D. Server berhasil diperbarui

6. **Function Dart yang digunakan untuk mengubah teks JSON menjadi struktur data Dart adalah...**
   - A. `jsonEncode()`
   - B. `jsonParse()`
   - C. `jsonDecode()`
   - D. `jsonRead()`

7. **Apa fungsi `Pelanggan.fromJson()` pada SmartLaundry?**
   - A. Mengonversi Map hasil decoding JSON menjadi object Pelanggan
   - B. Menghapus data pelanggan
   - C. Membuka koneksi database
   - D. Menampilkan halaman pelanggan

8. **Widget Flutter yang digunakan untuk membangun UI berdasarkan kondisi Future adalah...**
   - A. GridView
   - B. StreamController
   - C. TextFormField
   - D. FutureBuilder

9. **Perhatikan kode berikut:**
   ```dart
   if (snapshot.hasError) {
     return const Text('Gagal mengambil data');
   }
   ```
   **Kode tersebut digunakan untuk...**
   - A. Menampilkan loading
   - B. Menangani kondisi error
   - C. Mengonversi JSON
   - D. Mengirim HTTP POST

10. **Mengapa `ApiService` dipisahkan dari Screen?**
    - A. Agar semua widget menjadi StatefulWidget
    - B. Agar aplikasi tidak membutuhkan internet
    - C. Agar komunikasi API dan tampilan memiliki tanggung jawab yang terpisah
    - D. Agar data tidak perlu menggunakan model

### Pertanyaan Diskusi
1. Apa perbedaan synchronous dan asynchronous programming?
2. Mengapa pengambilan data dari server menggunakan asynchronous programming?
3. Apa perbedaan Future dan Stream?
4. Apa fungsi keyword `async` dan `await`?
5. Mengapa exception handling penting dalam penggunaan REST API?
6. Apa perbedaan HTTP GET dan POST?
7. Mengapa aplikasi Flutter tidak sebaiknya terhubung langsung ke database MySQL?
8. Apa fungsi JSON dalam komunikasi client-server?
9. Mengapa JSON perlu dikonversi menjadi object Dart?
10. Apa perbedaan `fromJson()` dan `toJson()`?
11. Apa perbedaan `FutureBuilder` dan `Provider` dalam pengelolaan data API?
12. Mengapa Future untuk pengambilan data awal sebaiknya tidak dibuat berulang kali dalam method `build()`?
13. Apa yang terjadi apabila server mengubah harga laundry?
14. Bagaimana cara aplikasi menangani request yang gagal?
15. Mengapa status loading, success, empty, dan error perlu dibedakan?

---

# RANGKUMAN

| Konsep | Fungsi |
| :--- | :--- |
| **Asynchronous Programming** | Menangani operasi asynchronous |
| **Future** | Representasi hasil operasi mendatang |
| **Stream** | Rangkaian event asynchronous |
| **`async`** | Mendeklarasikan function asynchronous |
| **`await`** | Menunggu penyelesaian Future |
| **`try-catch`** | Menangani exception |
| **`finally`** | Menjalankan proses akhir |
| **REST API** | Antarmuka komunikasi client-server |
| **HTTP GET** | Mengambil data dari server |
| **Endpoint** | Alamat resource API |
| **HTTP Status Code** | Informasi hasil request |
| **JSON** | Format pertukaran data |
| **`jsonDecode()`** | Mengolah teks JSON |
| **`jsonEncode()`** | Menghasilkan teks JSON |
| **`fromJson()`** | Mengonversi Map menjadi object |
| **`toJson()`** | Mengonversi object menjadi Map |
| **`FutureBuilder`** | Menampilkan UI berdasarkan Future |
| **`ApiService`** | Mengelola komunikasi HTTP |
| **`Provider`** | Mengelola state asynchronous |
| **`RefreshIndicator`** | Memperbarui daftar data (*pull to refresh*) |

---

# REFERENSI

1. Dart Team. (n.d.). *Asynchronous Programming*. https://dart.dev/language/async
2. Dart Team. (n.d.). *Write Asynchronous Code*. https://dart.dev/learn/tutorial/async
3. Dart Team. (n.d.). *Asynchronous Programming: Streams*. https://dart.dev/libraries/async/using-streams
4. Dart Team. (n.d.). *Dart Async Library*. https://api.dart.dev/dart-async/
5. Flutter Team. (n.d.). *Fetch Data from the Internet*. https://docs.flutter.dev/cookbook/networking/fetch-data
6. Flutter Team. (n.d.). *Flutter Networking Cookbook*. https://docs.flutter.dev/cookbook/networking
7. Flutter Team. (n.d.). *Parse JSON in the Background*. https://docs.flutter.dev/cookbook/networking/background-parsing
8. Flutter Team. (n.d.). *Send Data to the Internet*. https://docs.flutter.dev/cookbook/networking/send-data
9. Dart Team. (n.d.). *HTTP Package*. https://pub.dev/packages/http
10. *Provider Package*. https://pub.dev/packages/provider
11. Windmill, E. (2020). *Flutter in Action*. Manning Publications.
12. Napoli, M. L. (2020). *Beginning Flutter: A Hands On Guide to App Development*. Wiley.