# MODUL PEMBELAJARAN 10
## STATE MANAGEMENT PADA FLUTTER

**BAHASA PEMROGRAMAN II – S1 SI**
**Penyusun:** Stevi Ema Wijayanti
**Tanggal:** 23 November 2026

---

## FLUTTER DAN DART

Modul 10 merupakan kelanjutan dari Modul 9 yang membahas Form, Event Handling, Navigation, serta pengelolaan data pelanggan pada aplikasi SmartLaundry.

Pada modul ini, mahasiswa akan mempelajari bagaimana mengelola perubahan data dan memastikan antarmuka aplikasi selalu menampilkan informasi sesuai dengan kondisi terbaru. Konsep tersebut dikenal dengan istilah **State Management**.

Praktikum difokuskan pada pengembangan fitur **Transaksi Baru** dan **Tambah Layanan Laundry**, mulai dari pemilihan jenis layanan, durasi pengerjaan, berat laundry, harga satuan, catatan item, hingga perhitungan subtotal transaksi secara otomatis.

Mahasiswa juga akan diperkenalkan pada penggunaan **Provider** sebagai salah satu pendekatan pengelolaan state yang dapat digunakan ketika aplikasi semakin kompleks.

### A. Capaian Pembelajaran

Setelah mengikuti pembelajaran, mahasiswa mampu:

1. Menjelaskan pengertian dan fungsi state management.
2. Membedakan local state dan application state.
3. Memahami hubungan antara state dan user interface.
4. Mengelola perubahan state menggunakan `setState()`.
5. Memahami konsep lifting state up.
6. Memisahkan business logic dari user interface.
7. Menggunakan model dan collection untuk mengelola data transaksi.
8. Mengimplementasikan perhitungan subtotal secara dinamis.
9. Memahami konsep `ChangeNotifier` dan Provider.
10. Mengimplementasikan state management pada transaksi SmartLaundry.
11. Mengelola penambahan, perubahan, dan penghapusan item laundry.

### B. Target Pengembangan Project

Tampilan yang akan dikembangkan mengikuti referensi desain SmartLaundry yang telah digunakan pada modul sebelumnya.

> *[Gambar: mockup dua halaman.*
> *1. **Halaman Transaksi Baru** – kartu pelanggan Nadia Putri; Item Laundry berisi Cuci Setrika (3,5 kg × Rp8.000 = Rp28.000) dan Setrika Saja (3 kg × Rp5.000 = Rp15.000); tombol "+ Tambah Layanan"; Catatan transaksi; Estimasi Selesai; Subtotal Rp43.000; tombol "Lanjut Pembayaran".*
> *2. **Halaman Tambah Layanan** – pilihan layanan (Cuci Setrika, Cuci Kering, Setrika Saja, Bedcover); Durasi Reguler/Express; Berat (kg) dengan tombol − / +; Harga per kg Rp8.000; Catatan item; Subtotal Rp28.000; tombol "Tambahkan Item".]*

Pada Modul 10 seluruh data masih menggunakan data lokal sementara. Mahasiswa belum diwajibkan menggunakan REST API atau database MySQL.

---

# BAGIAN 1
# PERTEMUAN 19 – TEORI

## STATE MANAGEMENT

### Pengertian State Management

**State** merupakan data atau kondisi yang dapat berubah selama aplikasi berjalan dan dapat memengaruhi tampilan maupun perilaku aplikasi.

Contoh state pada SmartLaundry:

```dart
String layanan = 'Cuci Setrika';
String durasi = 'Reguler';
double berat = 3.5;
int harga = 8000;
```

Ketika berat laundry berubah, subtotal juga harus berubah.

```dart
double subtotal = berat * harga;
```

**State Management** merupakan proses mengelola perubahan data agar antarmuka aplikasi tetap sesuai dengan kondisi data terbaru.

---

### Jenis-jenis State

Dalam pengembangan Flutter, state dapat dibedakan menjadi dua kategori utama, yaitu *ephemeral state* atau **local state** dan *application state* atau **shared state**.

#### Local State

Local state merupakan state yang digunakan dalam satu widget atau satu halaman tertentu.

Contoh pada SmartLaundry:

- Status show/hide password.
- Layanan yang sedang dipilih.
- Berat laundry pada form tambah layanan.
- Status pilihan Reguler atau Express.
- Keyword pencarian pelanggan.

Contoh:

```dart
bool passwordVisible = false;
double berat = 1.0;
String durasi = 'Reguler';
```

Local state umumnya cukup dikelola menggunakan `StatefulWidget` dan `setState()`.

#### Application State

Application state merupakan data yang perlu digunakan bersama oleh beberapa bagian aplikasi.

Contoh:

- Data pengguna yang sedang login.
- Pelanggan yang dipilih.
- Daftar item dalam transaksi.
- Subtotal transaksi.
- Data transaksi yang akan dibayar.
- Hak akses Owner dan Staff.

| Local State | Application State |
|---|---|
| Lingkup satu widget atau halaman | Dapat digunakan beberapa widget atau halaman |
| Relatif sederhana | Dapat menjadi kompleks |
| Contoh: show/hide password | Contoh: keranjang transaksi |
| Umumnya menggunakan `setState()` | Dapat menggunakan Provider |

Application state tidak otomatis tersimpan secara permanen. Penyimpanan melalui database atau penyimpanan lokal merupakan tanggung jawab terpisah.

---

### Declarative UI pada Flutter

Flutter menggunakan pendekatan **declarative UI**. Artinya, programmer mendeskripsikan tampilan berdasarkan state yang sedang berlaku.

Secara sederhana:

$$UI = f(State)$$

Contoh:

```dart
Text('Berat: $berat kg')
```

Jika state `berat` berubah dari 1.0 menjadi 2.5, widget yang dibangun ulang akan menampilkan nilai terbaru. Programmer tidak perlu mencari komponen teks dan mengubah tampilannya satu per satu.

---

### State Management Menggunakan setState()

`setState()` merupakan mekanisme bawaan Flutter untuk memberi tahu framework bahwa state sebuah widget mengalami perubahan dan tampilan perlu dibangun ulang.

Contoh:

```dart
double berat = 1.0;

void tambahBerat() {
  setState(() {
    berat += 0.5;
  });
}
```

Untuk mengurangi berat:

```dart
void kurangiBerat() {
  if (berat > 0.5) {
    setState(() {
      berat -= 0.5;
    });
  }
}
```

Menghitung subtotal:

```dart
int harga = 8000;

int get subtotal {
  return (berat * harga).round();
}
```

> *[Simulasi perubahan state – "Counter Berat Laundry": pilihan Cuci Setrika — Rp8.000, berat 4 kg dengan tombol − / +, Subtotal Rp32.000; ditampilkan bersama `double berat = 4.0; int harga = 8000; int subtotal = (berat * harga).round();`]*

---

### Derived State

Derived state merupakan nilai yang diperoleh dari perhitungan state lain.

Contoh:

```dart
double berat = 3.5;
int harga = 8000;
```

Subtotal merupakan derived state dari `berat` dan `harga`. Sebaiknya subtotal tidak disimpan sebagai variabel terpisah yang harus diperbarui secara manual setiap kali terjadi perubahan.

Contoh yang disarankan:

```dart
int get subtotal {
  return (berat * harga).round();
}
```

Contoh menggunakan arrow function:

```dart
int get subtotal => (berat * harga).round();
```

Keuntungannya adalah subtotal selalu dihitung berdasarkan data terbaru sehingga mengurangi risiko ketidaksesuaian nilai.

---

### Permasalahan Penggunaan setState()

Penggunaan `setState()` sangat sesuai untuk widget sederhana. Namun ketika aplikasi berkembang, beberapa widget mungkin membutuhkan akses terhadap data yang sama.

Misalnya SmartLaundry memiliki halaman:

- Transaksi Baru
- Tambah Layanan
- Pembayaran
- Detail Transaksi
- Nota

Semua halaman tersebut membutuhkan informasi transaksi. Apabila setiap halaman menyimpan salinan data transaksi masing-masing, dapat terjadi permasalahan:

- Data yang tidak konsisten.
- Subtotal yang berbeda antarhalaman.
- Pengulangan business logic.
- Kesulitan mengirim data melalui banyak constructor.
- Kesulitan melakukan pemeliharaan aplikasi.

---

### Lifting State Up

*Lifting state up* adalah teknik memindahkan pengelolaan state ke parent widget yang dapat diakses oleh beberapa child widget.

```text
State terpisah:                       Lifting state up:
     Parent                                Parent
     /    \                            [ Shared State ]
Widget A  Widget B                        /        \
(State A) (State B)                  Widget A    Widget B
Data dapat tidak sinkron             Satu sumber data
```

Contoh dalam SmartLaundry, daftar item dikelola oleh halaman Transaksi Baru. Halaman Tambah Layanan hanya bertugas menghasilkan object item baru.

```dart
final item = await Navigator.push<ItemLaundry>(
  context,
  MaterialPageRoute(
    builder: (context) =>
        const AddServiceScreen(),
  ),
);

if (!mounted || item == null) return;

setState(() {
  daftarItem.add(item);
});
```

Pendekatan tersebut melanjutkan konsep pengiriman dan pengembalian data antarhalaman dari Modul 9.

---

### Separation of Concerns

*Separation of Concerns* merupakan prinsip memisahkan tanggung jawab setiap bagian program.

Pada SmartLaundry, kode dapat dipisahkan menjadi:

| Bagian | Tanggung Jawab |
|---|---|
| Model | Mendefinisikan struktur data |
| Screen | Menampilkan halaman aplikasi |
| Widget | Menampilkan komponen UI yang dapat digunakan kembali |
| Provider | Mengelola perubahan state |
| Service | Mengelola komunikasi dengan API pada modul berikutnya |
| Utility | Membantu format dan fungsi umum |

Contoh perhitungan harga laundry sebaiknya tidak ditulis berulang kali pada halaman Transaksi Baru, Pembayaran, dan Nota. Perhitungan dapat ditempatkan di dalam model atau class yang bertanggung jawab mengelola transaksi.

---

### Pengenalan Provider

**Provider** merupakan package Flutter yang membantu menyediakan dan mengakses data atau object state dari widget tree.

Dalam praktikum ini, Provider digunakan bersama `ChangeNotifier` untuk mengelola daftar item transaksi. Pendekatan ini juga digunakan dalam contoh pengelolaan keranjang belanja pada dokumentasi resmi Flutter.

Konsep utama yang dipelajari:

| Komponen | Fungsi |
|---|---|
| `ChangeNotifier` | Class yang dapat memberitahukan perubahan data |
| `ChangeNotifierProvider` | Menyediakan object notifier kepada widget turunannya |
| `notifyListeners()` | Memberitahukan listener bahwa data berubah |
| `Consumer` | Membangun UI berdasarkan perubahan object yang diamati |
| `context.watch()` | Mengakses data sekaligus mendengarkan perubahan |
| `context.read()` | Mengakses data tanpa mendengarkan perubahan |
| `context.select()` | Mendengarkan bagian tertentu dari data |

#### Arsitektur State Management Provider

```text
┌──────────────────────────────────────────┐
│          ChangeNotifierProvider          │
└──────────────────────────────────────────┘
                    │
┌──────────────────────────────────────────┐
│            TransactionProvider           │
│   List<ItemLaundry>                      │
│   tambahItem() / hapusItem()             │
│   subtotal / notifyListeners()           │
└──────────────────────────────────────────┘
          │            │            │
     Transaksi    Pembayaran       Nota
    (Widget UI)   (Widget UI)  (Widget UI)

Beberapa halaman mengakses sumber state yang sama
```

---

### ChangeNotifier

`ChangeNotifier` merupakan class dari Flutter yang memungkinkan object memberitahukan perubahan kepada listener.

Contoh sederhana:

```dart
import 'package:flutter/foundation.dart';

class CounterProvider extends ChangeNotifier {
  int _jumlah = 0;

  int get jumlah => _jumlah;

  void tambah() {
    _jumlah++;
    notifyListeners();
  }

  void reset() {
    _jumlah = 0;
    notifyListeners();
  }
}
```

Perhatikan penerapan materi OOP:

| Kode | Konsep OOP |
|---|---|
| `extends ChangeNotifier` | Inheritance |
| `_jumlah` | Encapsulation |
| `get jumlah` | Getter |
| `tambah()` | Method |
| `reset()` | Method |

---

### context.watch() dan context.read()

Provider menyediakan beberapa cara mengakses object melalui `BuildContext`. `watch()` digunakan untuk mendengarkan perubahan, sedangkan `read()` digunakan untuk memperoleh object tanpa berlangganan perubahan tersebut.

Contoh membaca nilai untuk ditampilkan:

```dart
final counter = context.watch<CounterProvider>();

return Text('${counter.jumlah}');
```

Contoh mengubah data melalui tombol:

```dart
ElevatedButton(
  onPressed: () {
    context.read<CounterProvider>().tambah();
  },
  child: const Text('Tambah'),
)
```

Cara mudah mengingatnya:

| Method | Penggunaan |
|---|---|
| `watch()` | UI perlu mengikuti perubahan data |
| `read()` | Menjalankan aksi melalui callback |
| `select()` | UI hanya mengikuti bagian data tertentu |

---

# BAGIAN 2
# PERTEMUAN 20 – PRAKTIKUM

## PRAKTIKUM 1 – PERSIAPAN PROJECT

Lanjutkan project SmartLaundry dari Modul 9. Tidak perlu membuat project baru.

Jalankan perintah berikut melalui terminal Visual Studio Code:

```bash
flutter pub add provider
```

Kemudian siapkan struktur project:

```text
lib/
├── main.dart
│
├── models/
│   ├── pelanggan.dart
│   ├── layanan.dart                    [BARU]
│   └── item_laundry.dart               [BARU]
│
├── providers/
│   └── transaction_provider.dart       [BARU]
│
├── screens/
│   ├── welcome_screen.dart
│   ├── login_screen.dart
│   ├── dashboard_screen.dart
│   ├── owner_dashboard.dart
│   ├── staff_dashboard.dart
│   ├── profile_screen.dart
│   ├── customer_screen.dart
│   ├── add_customer_screen.dart
│   ├── transaction_screen.dart         [UPDATE]
│   ├── add_service_screen.dart         [BARU]
│   └── payment_preview_screen.dart     [BARU]
│
├── widgets/
│   ├── customer_card.dart
│   ├── dashboard_header.dart
│   ├── summary_card.dart
│   ├── transaction_card.dart
│   └── laundry_item_card.dart          [BARU]
│
├── utils/
│   └── currency_formatter.dart         [BARU]
│
└── theme/
    └── app_theme.dart
```

> **Tugas:** Screenshot struktur project Smart Laundry yang kamu buat! Pastikan sama dengan contoh di atas.

---

## PRAKTIKUM 2 – MEMBUAT MODEL LAYANAN LAUNDRY

SmartLaundry mempunyai beberapa jenis layanan dengan tarif yang berbeda. Gunakan tarif simulasi berikut:

| Layanan | Satuan | Reguler | Express |
|---|---|---|---|
| Cuci Setrika | kg | Rp8.000 | Rp12.000 |
| Cuci Kering | kg | Rp6.000 | Rp9.000 |
| Setrika Saja | kg | Rp5.000 | Rp8.000 |
| Bedcover | pcs | Rp25.000 | Rp35.000 |

Buat file: `lib/models/layanan.dart`

Kemudian tambahkan baris kode berikut:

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
    return durasi == 'Express'
        ? hargaExpress
        : hargaReguler;
  }
}
```

Tambahkan data dummy pada file yang sama:

```dart
const List<Layanan> daftarLayanan = [
  Layanan(
    id: 'L001',
    nama: 'Cuci Setrika',
    satuan: 'kg',
    hargaReguler: 8000,
    hargaExpress: 12000,
  ),
  Layanan(
    id: 'L002',
    nama: 'Cuci Kering',
    satuan: 'kg',
    hargaReguler: 6000,
    hargaExpress: 9000,
  ),
  Layanan(
    id: 'L003',
    nama: 'Setrika Saja',
    satuan: 'kg',
    hargaReguler: 5000,
    hargaExpress: 8000,
  ),
  Layanan(
    id: 'L004',
    nama: 'Bedcover',
    satuan: 'pcs',
    hargaReguler: 25000,
    hargaExpress: 35000,
  ),
];
```

Pada Modul 11, data tersebut nantinya dapat diganti dengan data layanan yang diperoleh melalui REST API.

---

## PRAKTIKUM 3 – MEMBUAT MODEL ITEM LAUNDRY

Setiap transaksi dapat memiliki beberapa item layanan. Misalnya:

| Layanan | Durasi | Jumlah | Harga Satuan | Subtotal |
|---|---|---|---|---|
| Cuci Setrika | Reguler | 3,5 kg | Rp8.000 | Rp28.000 |
| Setrika Saja | Reguler | 3 kg | Rp5.000 | Rp15.000 |
| **Total** | | | | **Rp43.000** |

Buat file: `lib/models/item_laundry.dart`

Kemudian implementasikan baris kode berikut:

```dart
import 'layanan.dart';

class ItemLaundry {
  final String id;
  final Layanan layanan;
  final String durasi;
  final double jumlah;
  final int harga;
  final String? catatan;

  const ItemLaundry({
    required this.id,
    required this.layanan,
    required this.durasi,
    required this.jumlah,
    required this.harga,
    this.catatan,
  });

  int get subtotal {
    return (jumlah * harga).round();
  }
}
```

**Analisis property**

| Property | Tipe Data | Keterangan |
|---|---|---|
| `id` | `String` | Identitas item transaksi |
| `layanan` | `Layanan` | Object layanan yang dipilih |
| `durasi` | `String` | Reguler atau Express |
| `jumlah` | `double` | Berat atau jumlah item |
| `harga` | `int` | Harga per satuan dalam rupiah |
| `catatan` | `String?` | Catatan tambahan yang opsional |
| `subtotal` | `int` | Hasil perhitungan jumlah × harga |

Penggunaan `double` diperlukan karena berat laundry dapat berupa angka pecahan, misalnya 2,5 kg. Untuk layanan dengan satuan `pcs`, jumlah dibatasi menjadi bilangan bulat pada form. Harga dan subtotal menggunakan `int` untuk menyimpan nominal rupiah bulat.

---

## PRAKTIKUM 4 – MEMBUAT CURRENCY FORMATTER

Agar nominal uang mudah dibaca, buat function untuk mengubah angka menjadi format rupiah.

Buat file: `lib/utils/currency_formatter.dart`

Isikan baris kode berikut:

```dart
String formatRupiah(int nominal) {
  final angka = nominal.toString();

  final hasil = angka.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );

  return 'Rp$hasil';
}
```

Contoh penggunaan:

```dart
print(formatRupiah(8000));
print(formatRupiah(28000));
print(formatRupiah(1500000));
```

Output:

```text
Rp8.000
Rp28.000
Rp1.500.000
```

Function sederhana ini digunakan untuk nominal nonnegatif pada praktikum. Untuk kebutuhan internasionalisasi yang lebih lengkap, mahasiswa dapat mempelajari package `intl` sebagai pengayaan.

---

## PRAKTIKUM 5 – MEMBUAT TRANSAKSI PROVIDER

Provider bertugas mengelola pelanggan, item laundry, catatan transaksi, dan estimasi selesai.

Buat file: `lib/providers/transaction_provider.dart`

Isikan baris kode berikut:

```dart
import 'package:flutter/foundation.dart';

import '../models/pelanggan.dart';
import '../models/item_laundry.dart';

class TransactionProvider extends ChangeNotifier {
  Pelanggan? _pelanggan;

  final List<ItemLaundry> _items = [];

  String _catatan = '';

  DateTime? _estimasiSelesai;

  Pelanggan? get pelanggan => _pelanggan;

  List<ItemLaundry> get items =>
      List.unmodifiable(_items);

  String get catatan => _catatan;

  DateTime? get estimasiSelesai =>
      _estimasiSelesai;

  int get jumlahItem => _items.length;

  bool get isEmpty => _items.isEmpty;

  int get subtotal {
    return _items.fold<int>(
      0,
      (total, item) => total + item.subtotal,
    );
  }

  void pilihPelanggan(Pelanggan pelanggan) {
    _pelanggan = pelanggan;
    notifyListeners();
  }

  void tambahItem(ItemLaundry item) {
    _items.add(item);
    notifyListeners();
  }

  void ubahItem(ItemLaundry itemBaru) {
    final index = _items.indexWhere(
      (item) => item.id == itemBaru.id,
    );

    if (index == -1) return;

    _items[index] = itemBaru;

    notifyListeners();
  }

  void hapusItem(String id) {
    _items.removeWhere(
      (item) => item.id == id,
    );

    notifyListeners();
  }

  void ubahCatatan(String value) {
    _catatan = value;
    notifyListeners();
  }

  void ubahEstimasi(DateTime value) {
    _estimasiSelesai = value;
    notifyListeners();
  }

  void reset() {
    _pelanggan = null;
    _items.clear();
    _catatan = '';
    _estimasiSelesai = null;

    notifyListeners();
  }
}
```

**Analisis fungsi Provider**

| Method | Fungsi |
|---|---|
| `pilihPelanggan()` | Menentukan pelanggan transaksi |
| `tambahItem()` | Menambahkan item laundry |
| `ubahItem()` | Mengubah item berdasarkan ID |
| `hapusItem()` | Menghapus item berdasarkan ID |
| `ubahCatatan()` | Memperbarui catatan transaksi |
| `ubahEstimasi()` | Menentukan estimasi selesai |
| `reset()` | Mengosongkan transaksi |

**Penggunaan `fold()`**

Method `fold()` digunakan untuk mengakumulasi seluruh nilai dalam collection menjadi satu nilai.

```dart
int get subtotal {
  return _items.fold<int>(
    0,
    (total, item) => total + item.subtotal,
  );
}
```

Contoh proses:

```text
Nilai awal   +   Item 1    +   Item 2
  Rp0            Rp28.000      Rp15.000
                    ↓
              Hasil fold()
                Rp43.000
```

---

## PRAKTIKUM 6 – MENDAFTARKAN PROVIDER

Ubah file: `lib/main.dart`

Modifikasi agar baris kode menjadi seperti berikut:

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/transaction_provider.dart';
import 'theme/app_theme.dart';
import 'screens/welcome_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) =>
          TransactionProvider(),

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

Dengan posisi `ChangeNotifierProvider` di atas `MaterialApp`, halaman-halaman di dalam aplikasi dapat mengakses object `TransactionProvider` yang sama.

---

## PRAKTIKUM 7 – MEMBUAT HALAMAN TAMBAH LAYANAN

Halaman Tambah Layanan memiliki komponen:

- Pilihan jenis layanan.
- Pilihan durasi Reguler atau Express.
- Jumlah berat atau jumlah barang.
- Harga satuan.
- Catatan item.
- Subtotal item.
- Tombol Tambahkan Item.

Pada halaman ini gunakan **local state** dengan `setState()`. Provider digunakan setelah item yang valid diserahkan kepada halaman transaksi.

Buat file: `lib/screens/add_service_screen.dart`

Isikan baris kode seperti berikut:

```dart
import 'package:flutter/material.dart';

import '../models/layanan.dart';
import '../models/item_laundry.dart';
import '../utils/currency_formatter.dart';

class AddServiceScreen extends StatefulWidget {
  final ItemLaundry? itemAwal;

  const AddServiceScreen({
    super.key,
    this.itemAwal,
  });

  @override
  State<AddServiceScreen> createState() =>
      _AddServiceScreenState();
}

class _AddServiceScreenState
    extends State<AddServiceScreen> {

  late Layanan layanan;
  late String durasi;
  late double jumlah;

  final catatanController =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    layanan = widget.itemAwal?.layanan
        ?? daftarLayanan.first;

    durasi = widget.itemAwal?.durasi
        ?? 'Reguler';

    jumlah = widget.itemAwal?.jumlah
        ?? 1.0;

    catatanController.text =
        widget.itemAwal?.catatan ?? '';
  }

  int get harga => layanan.getHarga(durasi);

  int get subtotal => (jumlah * harga).round();

  double get step =>
      layanan.satuan == 'kg' ? 0.5 : 1.0;

  void pilihLayanan(Layanan value) {
    setState(() {
      if (layanan.satuan != value.satuan) {
        jumlah = 1.0;
      }

      layanan = value;
    });
  }

  void tambahJumlah() {
    setState(() {
      jumlah += step;
    });
  }

  void kurangiJumlah() {
    if (jumlah - step >= step) {
      setState(() {
        jumlah -= step;
      });
    }
  }

  void simpanItem() {
    final catatan =
        catatanController.text.trim();

    final item = ItemLaundry(
      id: widget.itemAwal?.id ??
          DateTime.now()
              .microsecondsSinceEpoch
              .toString(),

      layanan: layanan,

      durasi: durasi,

      jumlah: jumlah,

      harga: harga,

      catatan: catatan.isEmpty
          ? null
          : catatan,
    );

    Navigator.pop(context, item);
  }

  @override
  void dispose() {
    catatanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jumlahText = layanan.satuan == 'pcs'
        ? jumlah.toInt().toString()
        : jumlah.toStringAsFixed(1)
            .replaceAll('.', ',');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.itemAwal == null
              ? 'Tambah Layanan'
              : 'Edit Layanan',
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              const Text(
                'Pilih Layanan Laundry',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              ...daftarLayanan.map((item) {
                final selected =
                    layanan.id == item.id;

                return Card(
                  color: selected
                      ? Colors.blue.shade50
                      : Colors.white,

                  child: ListTile(
                    leading: const Icon(
                      Icons.local_laundry_service,
                      color: Colors.blue,
                    ),

                    title: Text(item.nama),

                    trailing: Icon(
                      selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,

                      color: selected
                          ? Colors.blue
                          : Colors.grey,
                    ),

                    onTap: () {
                      pilihLayanan(item);
                    },
                  ),
                );
              }),

              const SizedBox(height: 24),

              const Text(
                'Durasi',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,

                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'Reguler',
                      label: Text('Reguler'),
                    ),
                    ButtonSegment(
                      value: 'Express',
                      label: Text('Express'),
                    ),
                  ],

                  selected: {durasi},

                  onSelectionChanged: (value) {
                    setState(() {
                      durasi = value.first;
                    });
                  },
                ),
              ),

              const SizedBox(height: 24),

              Text(
                layanan.satuan == 'kg'
                    ? 'Berat Laundry (kg)'
                    : 'Jumlah Barang (pcs)',

                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Card(
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,

                  children: [
                    IconButton(
                      onPressed: jumlah > step
                          ? kurangiJumlah
                          : null,

                      icon: const Icon(
                        Icons.remove,
                      ),
                    ),

                    const SizedBox(width: 20),

                    Text(
                      jumlahText,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(width: 20),

                    IconButton(
                      onPressed: tambahJumlah,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              ListTile(
                title: Text(
                  'Harga per ${layanan.satuan}',
                ),

                trailing: Text(
                  formatRupiah(harga),

                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                controller: catatanController,

                maxLines: 3,

                decoration: const InputDecoration(
                  labelText: 'Catatan Item',
                  hintText: 'Catatan tambahan',
                  prefixIcon: Icon(Icons.notes),
                ),
              ),

              const SizedBox(height: 24),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),

                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,

                    children: [
                      const Text(
                        'Subtotal',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Text(
                        formatRupiah(subtotal),

                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),

          child: ElevatedButton.icon(
            onPressed: simpanItem,

            icon: Icon(
              widget.itemAwal == null
                  ? Icons.add
                  : Icons.save,
            ),

            label: Text(
              widget.itemAwal == null
                  ? 'Tambahkan Item'
                  : 'Simpan Perubahan',
            ),
          ),
        ),
      ),
    );
  }
}
```

**Analisis source code**

| Bagian | Fungsi |
|---|---|
| `itemAwal` | Menerima item yang akan diedit |
| `initState()` | Menginisialisasi nilai awal |
| `layanan` | Menyimpan layanan yang dipilih |
| `durasi` | Menyimpan pilihan durasi |
| `jumlah` | Menyimpan berat atau jumlah barang |
| `step` | Menentukan penambahan 0,5 kg atau 1 pcs |
| `harga` | Menghitung harga sesuai durasi |
| `subtotal` | Menghitung nominal item |
| `setState()` | Memperbarui UI |
| `simpanItem()` | Membentuk object `ItemLaundry` |
| `Navigator.pop()` | Mengembalikan item ke halaman transaksi |

> *[Simulasi Halaman Tambah Layanan: daftar Cuci Setrika (terpilih), Cuci Kering, Setrika Saja, Bedcover; Durasi Reguler/Express; Berat 1 kg dengan tombol − / +; Harga per kg Rp8.000; Catatan item; Subtotal Rp8.000; tombol "+ Tambahkan Item"; di bawahnya ringkasan "Transaksi Nadia Putri" berisi Cuci Setrika Reguler 3,5 kg × Rp8.000 "Pisahkan pakaian putih" Rp28.000, dan Subtotal Transaksi Rp28.000 (1 item layanan)]*

---

## PRAKTIKUM 8 – MEMBUAT REUSABLE LAUNDRY ITEM CARD

Setiap item transaksi ditampilkan dalam bentuk kartu yang dapat digunakan kembali.

> *[Gambar: dua kartu item – "Cuci Setrika, Reguler, 3,5 kg × Rp8.000, Rp28.000" dan "Setrika Saja, Reguler, 3 kg × Rp5.000, Rp15.000", masing-masing dengan ikon edit (biru) dan hapus (merah)]*

Buat file: `lib/widgets/laundry_item_card.dart`

Isikan baris kode berikut:

```dart
import 'package:flutter/material.dart';

import '../models/item_laundry.dart';
import '../utils/currency_formatter.dart';

class LaundryItemCard extends StatelessWidget {
  final ItemLaundry item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const LaundryItemCard({
    super.key,
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final jumlahText = item.jumlah
        .toString()
        .replaceFirst(RegExp(r'\.0$'), '')
        .replaceAll('.', ',');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),

        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            const CircleAvatar(
              child: Icon(
                Icons.local_laundry_service,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [
                  Text(
                    item.layanan.nama,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(item.durasi),

                  Text(
                    '$jumlahText '
                    '${item.layanan.satuan} × '
                    '${formatRupiah(item.harga)}',
                  ),

                  if (item.catatan != null)
                    Text(
                      item.catatan!,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),

                  const SizedBox(height: 6),

                  Text(
                    formatRupiah(item.subtotal),

                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            Column(
              children: [
                IconButton(
                  onPressed: onEdit,

                  icon: const Icon(
                    Icons.edit_outlined,
                    color: Colors.blue,
                  ),
                ),

                IconButton(
                  onPressed: onDelete,

                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
```

Widget tersebut tidak bertanggung jawab mengubah data secara langsung. Aksi edit dan hapus diterima melalui callback.

---

## PRAKTIKUM 9 – MENGEMBANGKAN HALAMAN TRANSAKSI BARU

Ubah file `transaction_screen.dart` dari Modul 9 agar dapat menampilkan daftar item laundry, subtotal dinamis, catatan transaksi, dan estimasi selesai.

### 1. Import dan struktur class

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pelanggan.dart';
import '../models/item_laundry.dart';

import '../providers/transaction_provider.dart';

import '../widgets/customer_card.dart';
import '../widgets/laundry_item_card.dart';

import '../utils/currency_formatter.dart';

import 'customer_screen.dart';
import 'add_service_screen.dart';
import 'payment_preview_screen.dart';

class TransactionScreen extends StatefulWidget {
  final Pelanggan pelanggan;
  final List<Pelanggan> daftarPelanggan;

  const TransactionScreen({
    super.key,
    required this.pelanggan,
    required this.daftarPelanggan,
  });

  @override
  State<TransactionScreen> createState() =>
      _TransactionScreenState();
}
```

### 2. Membuat State dan menambahkan item

Tambahkan class berikut. Seluruh method pada langkah 2–6 ditempatkan di dalam class `_TransactionScreenState` yang sama.

```dart
class _TransactionScreenState
    extends State<TransactionScreen> {

  Future<void> tambahLayanan() async {
    final item = await Navigator.push<ItemLaundry>(
      context,

      MaterialPageRoute(
        builder: (context) =>
            const AddServiceScreen(),
      ),
    );

    if (!mounted || item == null) return;

    context.read<TransactionProvider>()
        .tambahItem(item);
  }

  // Tambahkan method pada langkah berikutnya.
}
```

Ketika halaman Tambah Layanan mengembalikan object item, Provider menambahkan object tersebut ke dalam daftar item.

### 3. Membuat function edit dan hapus

```dart
Future<void> editItem(ItemLaundry item) async {
  final hasil = await Navigator.push<ItemLaundry>(
    context,

    MaterialPageRoute(
      builder: (context) => AddServiceScreen(
        itemAwal: item,
      ),
    ),
  );

  if (!mounted || hasil == null) return;

  context.read<TransactionProvider>()
      .ubahItem(hasil);
}
```

Hapus item menggunakan dialog konfirmasi:

```dart
Future<void> hapusItem(ItemLaundry item) async {
  final konfirmasi = await showDialog<bool>(
    context: context,

    builder: (dialogContext) {
      return AlertDialog(
        title: const Text('Hapus Item'),

        content: Text(
          'Hapus layanan ${item.layanan.nama}?',
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(
                dialogContext,
                false,
              );
            },
            child: const Text('Batal'),
          ),

          TextButton(
            onPressed: () {
              Navigator.pop(
                dialogContext,
                true,
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      );
    },
  );

  if (!mounted || konfirmasi != true) return;

  context.read<TransactionProvider>()
      .hapusItem(item.id);
}
```

### 4. Membuat function mengganti pelanggan

```dart
Future<void> ubahPelanggan() async {
  final hasil = await Navigator.push<Pelanggan>(
    context,

    MaterialPageRoute(
      builder: (context) => CustomerScreen(
        daftarPelanggan:
            widget.daftarPelanggan,
      ),
    ),
  );

  if (!mounted || hasil == null) return;

  context.read<TransactionProvider>()
      .pilihPelanggan(hasil);
}
```

### 5. Membuat function estimasi selesai

Gunakan `showDatePicker()` dan `showTimePicker()`.

Isikan baris kode berikut:

```dart
Future<void> pilihEstimasi() async {
  final sekarang = DateTime.now();

  final tanggal = await showDatePicker(
    context: context,

    initialDate: sekarang.add(
      const Duration(days: 1),
    ),

    firstDate: sekarang,

    lastDate: sekarang.add(
      const Duration(days: 365),
    ),
  );

  if (!mounted || tanggal == null) return;

  final waktu = await showTimePicker(
    context: context,

    initialTime: const TimeOfDay(
      hour: 17,
      minute: 0,
    ),
  );

  if (!mounted || waktu == null) return;

  final estimasi = DateTime(
    tanggal.year,
    tanggal.month,
    tanggal.day,
    waktu.hour,
    waktu.minute,
  );

  if (estimasi.isBefore(DateTime.now())) {
    ScaffoldMessenger.of(context)
        .showSnackBar(
      const SnackBar(
        content: Text(
          'Estimasi tidak boleh di masa lalu',
        ),
      ),
    );

    return;
  }

  context.read<TransactionProvider>()
      .ubahEstimasi(estimasi);
}
```

Tambahkan function format estimasi:

```dart
String formatEstimasi(DateTime? tanggal) {
  if (tanggal == null) {
    return 'Pilih estimasi';
  }

  final jam = tanggal.hour
      .toString()
      .padLeft(2, '0');

  final menit = tanggal.minute
      .toString()
      .padLeft(2, '0');

  return '${tanggal.day}/${tanggal.month}/'
      '${tanggal.year}, $jam:$menit';
}
```

### 6. Membuat tampilan utama transaksi

Tambahkan method `build()`:

```dart
@override
Widget build(BuildContext context) {
  final transaksi =
      context.watch<TransactionProvider>();

  final pelanggan =
      transaksi.pelanggan ?? widget.pelanggan;

  return Scaffold(
    appBar: AppBar(
      title: const Text('Transaksi Baru'),
    ),

    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [
            CustomerCard(
              pelanggan: pelanggan,
              onTap: ubahPelanggan,
            ),

            const SizedBox(height: 24),

            const Text(
              'Item Laundry',

              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            if (transaksi.isEmpty)
              const Card(
                child: SizedBox(
                  height: 120,
                  width: double.infinity,

                  child: Center(
                    child: Text(
                      'Belum ada layanan',
                    ),
                  ),
                ),
              ),

            ...transaksi.items.map((item) {
              return LaundryItemCard(
                item: item,

                onEdit: () => editItem(item),

                onDelete: () => hapusItem(item),
              );
            }),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,

              child: OutlinedButton.icon(
                onPressed: tambahLayanan,

                icon: const Icon(Icons.add),

                label: const Text(
                  'Tambah Layanan',
                ),
              ),
            ),

            const SizedBox(height: 24),

            TextFormField(
              initialValue: transaksi.catatan,

              maxLines: 3,

              onChanged: (value) {
                context.read<TransactionProvider>()
                    .ubahCatatan(value);
              },

              decoration: const InputDecoration(
                labelText: 'Catatan Transaksi',
                prefixIcon: Icon(Icons.notes),
              ),
            ),

            const SizedBox(height: 16),

            Card(
              child: ListTile(
                leading: const Icon(
                  Icons.calendar_month,
                ),

                title: const Text(
                  'Estimasi Selesai',
                ),

                subtitle: Text(
                  formatEstimasi(
                    transaksi.estimasiSelesai,
                  ),
                ),

                trailing: const Icon(
                  Icons.chevron_right,
                ),

                onTap: pilihEstimasi,
              ),
            ),

            const SizedBox(height: 16),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),

                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,

                  children: [
                    const Text(
                      'Subtotal',

                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      formatRupiah(
                        transaksi.subtotal,
                      ),

                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),

    bottomNavigationBar: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),

        child: ElevatedButton(
          onPressed: transaksi.isEmpty
              ? null
              : () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const PaymentPreviewScreen(),
                    ),
                  );
                },

          child: const Text(
            'Lanjut Pembayaran',
          ),
        ),
      ),
    ),
  );
}
```

Perhatikan kode:

```dart
final transaksi = context.watch<TransactionProvider>();
```

Ketika Provider memanggil `notifyListeners()`, widget yang menggunakan `watch()` akan dijadwalkan untuk dibangun ulang.

Dengan demikian, ketika item ditambahkan, diubah, atau dihapus, daftar item dan subtotal dapat langsung menampilkan data terbaru.

---

## PRAKTIKUM 10 – MENGIRIM STATE KE HALAMAN PEMBAYARAN

Untuk membuktikan bahwa Provider dapat digunakan pada beberapa halaman, buat halaman preview pembayaran sederhana. Pada tahap ini mahasiswa belum diminta mengimplementasikan pembayaran secara lengkap.

Buat file: `lib/screens/payment_preview_screen.dart`

Isikan dengan baris kode berikut:

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';
import '../utils/currency_formatter.dart';

class PaymentPreviewScreen
    extends StatelessWidget {

  const PaymentPreviewScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final transaksi =
        context.watch<TransactionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran'),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),

        children: [
          Text(
            transaksi.pelanggan?.nama
                ?? 'Pelanggan',

            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          ...transaksi.items.map((item) {
            return ListTile(
              title: Text(item.layanan.nama),

              subtitle: Text(item.durasi),

              trailing: Text(
                formatRupiah(item.subtotal),
              ),
            );
          }),

          const Divider(),

          ListTile(
            title: const Text('Total Tagihan'),

            trailing: Text(
              formatRupiah(
                transaksi.subtotal,
              ),

              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

Pada contoh tersebut, tidak diperlukan constructor untuk mengirim seluruh item dan subtotal dari halaman Transaksi Baru ke halaman Pembayaran, karena keduanya membaca object Provider yang sama.

---

## PRAKTIKUM 11 – MENGINTEGRASIKAN DASHBOARD

Pada Modul 9, function `transaksiBaru()` digunakan untuk membuka halaman pemilihan pelanggan. Sekarang ubah function tersebut agar transaksi lama tidak tercampur dengan transaksi baru.

Tambahkan import pada `dashboard_screen.dart`:

```dart
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';
```

Kemudian sesuaikan function:

```dart
Future<void> transaksiBaru() async {
  final pelanggan = await Navigator.push<Pelanggan>(
    context,

    MaterialPageRoute(
      builder: (context) => CustomerScreen(
        daftarPelanggan: daftarPelanggan,
      ),
    ),
  );

  if (!mounted || pelanggan == null) return;

  final provider =
      context.read<TransactionProvider>();

  provider.reset();

  provider.pilihPelanggan(pelanggan);

  Navigator.push(
    context,

    MaterialPageRoute(
      builder: (context) => TransactionScreen(
        pelanggan: pelanggan,

        daftarPelanggan: daftarPelanggan,
      ),
    ),
  );
}
```

Pada praktikum ini diasumsikan pengguna hanya mengelola satu draft transaksi aktif. Fitur menyimpan beberapa draft transaksi dapat dikembangkan sebagai materi pengayaan.

Ketika pengguna logout, panggil `reset()` pada Provider untuk menghapus draft transaksi pengguna sebelumnya.

---

## PENGAYAAN MATERI

### Penggunaan Consumer

Selain `context.watch()`, mahasiswa dapat menggunakan widget `Consumer` untuk menampilkan data dari Provider.

Contoh:

```dart
Consumer<TransactionProvider>(
  builder: (context, transaksi, child) {
    return Text(
      formatRupiah(transaksi.subtotal),
    );
  },
)
```

Dengan `Consumer`, mahasiswa dapat menempatkan widget yang perlu mengikuti perubahan state pada lingkup yang lebih kecil.

### Penggunaan context.select()

Jika widget hanya membutuhkan subtotal, gunakan:

```dart
final subtotal =
    context.select<TransactionProvider, int>(
  (provider) => provider.subtotal,
);
```

Kemudian tampilkan:

```dart
Text(formatRupiah(subtotal))
```

Pendekatan ini dapat membantu mengurangi pembangunan ulang widget akibat perubahan property lain yang tidak digunakan oleh widget tersebut.

### Mengelola State dengan Beberapa Provider

Ketika aplikasi semakin besar, state dapat dipisahkan berdasarkan kebutuhan. Contoh pengembangan SmartLaundry nantinya:

```text
providers/
├── auth_provider.dart
├── customer_provider.dart
├── transaction_provider.dart
├── service_provider.dart
├── stock_provider.dart
└── payment_provider.dart
```

Pada kondisi tersebut, kita dapat menggunakan `MultiProvider`.

```dart
MultiProvider(
  providers: [
    ChangeNotifierProvider(
      create: (_) => TransactionProvider(),
    ),

    // Provider lainnya dapat
    // ditambahkan pada modul berikutnya.
  ],
  child: const SmartLaundryApp(),
)
```

Tidak semua data harus dimasukkan ke dalam satu Provider.

### Perbandingan Pendekatan State Management

| Pendekatan | Tingkat Kesulitan | Contoh Penggunaan |
|---|---|---|
| `setState()` | Dasar | Form, counter, password |
| `ValueNotifier` | Dasar | Perubahan nilai sederhana |
| Provider | Dasar–menengah | Keranjang dan transaksi |
| Riverpod | Menengah | Pengelolaan state lebih terstruktur |
| BLoC / Cubit | Menengah–lanjutan | Aplikasi dengan alur event dan state |
| Redux | Lanjutan | Pengelolaan state terpusat |

Pada mata kuliah ini, fokus pembelajaran cukup menggunakan `setState()` dan Provider. Mahasiswa tidak perlu mempelajari seluruh pendekatan secara bersamaan.

---

## LATIHAN

### Latihan 1 — Counter Berat Laundry

Buat aplikasi sederhana untuk menghitung biaya laundry berdasarkan berat.

Ketentuan:

- Berat awal 1 kg.
- Penambahan atau pengurangan sebesar 0,5 kg.
- Berat minimal 0,5 kg.
- Harga Rp8.000/kg.
- Subtotal berubah otomatis.
- Gunakan `StatefulWidget` dan `setState()`.

**Source code :**

**Output :**

### Latihan 2 — Pemilihan Durasi

Tambahkan pilihan Reguler dan Express.

Ketentuan:

| Durasi | Harga |
|---|---|
| Reguler | Rp8.000/kg |
| Express | Rp12.000/kg |

Ketika pilihan durasi berubah, harga satuan dan subtotal harus berubah secara otomatis.

**Source code :**

**Output :**

### Latihan 3 — Perhitungan Pembayaran Laundry

Sebuah transaksi laundry mempunyai subtotal Rp43.000. Pelanggan memperoleh diskon Rp3.000. Pelanggan dapat memilih pembayaran penuh, DP, atau bayar nanti.

Buat simulasi state pembayaran dengan ketentuan:

$$Total = Subtotal - Diskon$$

$$Sisa = Total - Nominal\ Pembayaran$$

Jika uang yang diserahkan pelanggan melebihi nominal yang akan dibayarkan, hitung uang kembalian.

> *[Gambar contoh "Pembayaran SmartLaundry": Subtotal Rp43.000; Diskon (Rp) 3000; Total Tagihan Rp40.000; pilihan Lunas / DP / Bayar Nanti (DP terpilih); Jumlah DP (Rp) 10000; Uang Diterima (Rp) 20000; Nominal pembayaran Rp10.000; Kembalian Rp10.000; Sisa Tagihan Rp30.000; Status jika pembayaran diproses: DP]*

**Source code :**

**Output :**

---

## TUGAS MINGGU 18

### Tugas Dynamic Transaction Management

Modifikasi transaksi yang ada di final project kalian masing-masing, ubah agar prosesnya menjadi dinamis seperti yang ada di aplikasi SmartLaundry!

Contoh:

**Pilihan layanan**

- Cuci Setrika.
- Cuci Kering.
- Setrika Saja.
- Bedcover.

Harga satuan harus menyesuaikan layanan yang dipilih.

**Multiple items**

Pelanggan laundry bisa memilih beberapa layanan sekaligus dalam 1 transaksi.

| Layanan | Jumlah | Subtotal |
|---|---|---|
| Cuci Setrika Reguler | 3.5 kg | Rp28.000 |
| Setrika Saja Reguler | 3 kg | Rp15.000 |
| Bedcover Express | 2 pcs | Rp70.000 |
| **Subtotal Transaksi** | | **Rp113.000** |

**Edit dan delete items**

Setiap item dapat diedit dan dihapus. Ketika item mengalami perubahan:

- Subtotal item harus diperbarui.
- Subtotal transaksi harus diperbarui.
- Jumlah item harus sesuai.
- Penghapusan item harus memiliki konfirmasi.

Gunakan `TransactionProvider` agar halaman Transaksi Baru dan halaman Pembayaran dapat menampilkan data transaksi dari sumber state yang sama.

**Source code :**

**Output :**

---

## KUIS MINGGU 18

**1. Apa yang dimaksud dengan state pada Flutter?**
- A. File konfigurasi aplikasi
- B. Data atau kondisi yang dapat memengaruhi tampilan aplikasi
- C. Database yang digunakan aplikasi
- D. Kumpulan asset gambar

**2. Show/hide password merupakan contoh....**
- A. REST API
- B. Application state yang wajib disimpan di database
- C. Local state
- D. Stateless data

**3. Method yang digunakan untuk memberi tahu Flutter bahwa local state berubah adalah....**
- A. setState()
- B. initState()
- C. dispose()
- D. runApp()

**4. Perhatikan kode berikut.**

```dart
double berat = 2.5;
int harga = 8000;

int get subtotal =>
    (berat * harga).round();
```

**Berapakah nilai subtotal?**
- A. 10.500
- B. 16.000
- C. 18.000
- D. 20.000

**5. Class yang digunakan untuk menyediakan mekanisme pemberitahuan perubahan kepada listener adalah....**
- A. StatelessWidget
- B. MaterialApp
- C. ChangeNotifier
- D. TextEditingController

**6. Method pada ChangeNotifier yang digunakan untuk memberitahukan perubahan data adalah....**
- A. updateState()
- B. notifyListeners()
- C. refreshWidget()
- D. dispose()

**7. Method Provider yang digunakan untuk mengakses data sekaligus mendengarkan perubahannya adalah....**
- A. context.watch()
- B. context.read()
- C. context.pop()
- D. context.push()

**8. Perhatikan kode berikut.**

```dart
context.read<TransactionProvider>().tambahItem(item);
```

**Apa fungsi kode tersebut?**
- A. Membuka halaman baru
- B. Membuat ulang seluruh aplikasi
- C. Menghapus seluruh transaksi
- D. Mengakses Provider dan menjalankan method tambahItem

**9. Apa tujuan penggunaan derived state?**
- A. Membuat seluruh variabel menjadi global
- B. Memperoleh nilai dari perhitungan state lain
- C. Menyimpan semua data ke MySQL
- D. Menggantikan seluruh function

**10. Apa manfaat utama memisahkan business logic dari UI?**
- A. Agar semua widget menjadi StatelessWidget
- B. Agar aplikasi tidak membutuhkan model
- C. Agar kode lebih terstruktur dan mudah dipelihara
- D. Agar aplikasi tidak membutuhkan state

### Pertanyaan Diskusi

1. Apa yang dimaksud dengan state management?
2. Apa perbedaan local state dan application state?
3. Kapan sebaiknya menggunakan `setState()`?
4. Mengapa penggunaan state yang terpisah pada beberapa halaman dapat menyebabkan data tidak konsisten?
5. Apa yang dimaksud dengan lifting state up?
6. Apa fungsi `ChangeNotifier`?
7. Apa yang terjadi jika programmer lupa memanggil `notifyListeners()`?
8. Apa perbedaan `context.watch()` dan `context.read()`?
9. Mengapa subtotal sebaiknya dihitung menggunakan getter?
10. Bagaimana cara Provider membantu pengelolaan transaksi SmartLaundry?
11. Mengapa form Tambah Layanan tetap dapat menggunakan `setState()` meskipun aplikasi menggunakan Provider?
12. Apakah penggunaan Provider menyebabkan data transaksi tersimpan secara permanen? Jelaskan.

---

## RANGKUMAN MINGGU 10

| Konsep | Fungsi |
|---|---|
| State | Data atau kondisi aplikasi |
| Local State | State dalam satu widget atau halaman |
| Application State | State yang digunakan bersama |
| `setState()` | Memberitahukan perubahan local state |
| Derived State | Nilai hasil perhitungan state lain |
| Lifting State Up | Memindahkan state ke parent bersama |
| `ChangeNotifier` | Object yang mendukung notifikasi perubahan |
| `ChangeNotifierProvider` | Menyediakan notifier pada widget tree |
| `notifyListeners()` | Memberitahukan perubahan kepada listener |
| `context.watch()` | Mengakses dan mendengarkan data |
| `context.read()` | Mengakses object tanpa mendengarkan |
| `Consumer` | Membangun UI berdasarkan perubahan Provider |
| `context.select()` | Mendengarkan bagian tertentu dari state |
| Separation of Concerns | Memisahkan tanggung jawab program |

**Hubungan konsep pada SmartLaundry:**

```text
Input Pengguna
      ↓
 Local State
      ↓
  setState
      ↓
Preview Subtotal Item
      ↓
Buat Object ItemLaundry
      ↓
TransactionProvider
      ↓
notifyListeners
      ├──────────────┬──────────────────┐
      ↓              ↓                  ↓
UI Transaksi Baru   Subtotal Transaksi   UI Pembayaran
```

---

## REFERENSI

1. Flutter Team. (n.d.). *State Management*. <https://docs.flutter.dev/data-and-backend/state-mgmt>
2. Flutter Team. (n.d.). *Introduction to State Management*. <https://docs.flutter.dev/data-and-backend/state-mgmt/intro>
3. Flutter Team. (n.d.). *Differentiate Between Ephemeral State and App State*. <https://docs.flutter.dev/data-and-backend/state-mgmt/ephemeral-vs-app>
4. Flutter Team. (n.d.). *Simple App State Management*. <https://docs.flutter.dev/data-and-backend/state-mgmt/simple>
5. Flutter Team. (n.d.). *State Management in Flutter*. <https://docs.flutter.dev/learn/pathway/tutorial/change-notifier>
6. Flutter Team. (n.d.). *Guide to App Architecture*. <https://docs.flutter.dev/app-architecture/guide>
7. Flutter Team. (n.d.). *ChangeNotifier Class*. <https://api.flutter.dev/flutter/foundation/ChangeNotifier-class.html>
8. *Provider — Flutter Package*. <https://pub.dev/packages/provider>
9. Dart Team. (n.d.). *Dart Language Documentation*. <https://dart.dev/language>
10. Windmill, E. (2020). *Flutter in Action*. Manning Publications.
11. Napoli, M. L. (2020). *Beginning Flutter: A Hands On Guide to App Development*. Wiley.