# MODUL PEMBELAJARAN 9
## FORM, EVENT HANDLING, DAN NAVIGATION PADA FLUTTER

**BAHASA PEMROGRAMAN II – S1 SI**
**Penyusun:** Stevi Ema Wijayanti
**Tanggal:** 23 November 2026

---

## FLUTTER DAN DART

Modul 9 merupakan kelanjutan dari Modul 8 yang membahas layout, user interface, reusable widget, Dashboard Owner, dan Dashboard Staff.

Pada modul ini, mahasiswa mulai mengembangkan aplikasi yang lebih interaktif. Pengguna tidak hanya melihat informasi, tetapi juga dapat memasukkan data, melakukan pencarian, memilih pelanggan, melakukan validasi input, dan berpindah antarhalaman.

Praktikum difokuskan pada **fitur pemilihan pelanggan dan penambahan pelanggan SmartLaundry** sebagai tahap awal proses pencatatan transaksi laundry.

### A. Capaian Pembelajaran

Setelah mengikuti pembelajaran, mahasiswa mampu:

1. Menjelaskan konsep form dan event handling pada Flutter.
2. Menggunakan TextField dan TextFormField.
3. Mengelola input menggunakan TextEditingController.
4. Menggunakan Form dan `GlobalKey<FormState>`.
5. Melakukan validasi input pengguna.
6. Menggunakan callback untuk menangani interaksi pengguna.
7. Mengimplementasikan pencarian data menggunakan collection.
8. Menggunakan Navigator untuk berpindah antarhalaman.
9. Mengirim dan mengembalikan data antarhalaman.
10. Mengimplementasikan form tambah pelanggan SmartLaundry.

### B. Target Pengembangan Project

Target tampilan terdiri dari tiga halaman:

1. **Pilih Pelanggan** – kolom pencarian "Cari pelanggan", daftar pelanggan (Nadia Putri – 0812 0000 1234, Budi Santoso – 0813 2222 4567, Pelanggan Umum – Tanpa nomor WhatsApp), dan tombol **+ Tambah Pelanggan**.
2. **Tambah Pelanggan** – input Nama pelanggan, Nomor WhatsApp, Alamat (Opsional), informasi "Data digunakan untuk transaksi.", dan tombol **Gunakan Pelanggan**.
3. **Transaksi Baru** – kartu pelanggan terpilih, bagian Item Laundry ("Belum ada layanan"), tombol **+ Tambah Layanan**, dan Subtotal **Rp0**.

> *[Gambar: mockup tiga halaman SmartLaundry – Pilih Pelanggan, Tambah Pelanggan, Transaksi Baru]*

**Alur pengembangan pada Modul 9:**

```text
Dashboard SmartLaundry
        ↓
   Pilih Pelanggan
        ↓
Pelanggan sudah terdaftar?
   ├── Ya    → Pilih pelanggan → Transaksi Baru
   └── Tidak → Form tambah pelanggan → Validasi input
                                          ├── Tidak valid → kembali ke Form tambah pelanggan
                                          └── Valid       → Pilih pelanggan → Transaksi Baru
```

Pada tahap ini, data pelanggan masih disimpan sementara dalam `List` di memori aplikasi. Koneksi REST API dan database MySQL akan dikembangkan pada modul berikutnya sesuai RPS. Halaman Transaksi Baru hanya menampilkan pelanggan yang dipilih, sedangkan pemilihan layanan dan perhitungan transaksi menjadi fokus Modul 10.

---

# BAGIAN 1
# PERTEMUAN 17 – TEORI

## FORM, EVENT HANDLING DAN NAVIGATION

### Konsep Form pada Flutter

`Form` merupakan bagian antarmuka aplikasi yang digunakan untuk menerima input dari pengguna. Pada aplikasi SmartLaundry, form akan digunakan pada berbagai fitur.

| Fitur | Input Pengguna |
|---|---|
| Login | Email dan password |
| Pelanggan | Nama, nomor WhatsApp, alamat |
| Transaksi | Pelanggan, layanan, berat laundry |
| Pembayaran | Diskon, nominal pembayaran, metode pembayaran |
| Stok | Nama barang, jumlah, satuan |
| Profil | Nama, email, nomor telepon |

Flutter menyediakan beberapa widget untuk menerima input pengguna.

| Widget | Fungsi |
|---|---|
| `TextField` | Input teks sederhana |
| `TextFormField` | Input teks yang mendukung validasi form |
| `Checkbox` | Pilihan dengan nilai boolean |
| `Radio` | Memilih salah satu opsi |
| `Switch` | Mengaktifkan atau menonaktifkan pilihan |
| `DropdownButtonFormField` | Memilih data dari daftar pilihan |
| `Slider` | Memilih nilai dalam rentang tertentu |
| `Form` | Mengelompokkan dan memvalidasi input |

---

### TextField

`TextField` merupakan widget dasar untuk menerima input teks dari pengguna.

Contoh:

```dart
TextField(
  decoration: const InputDecoration(
    labelText: 'Nama Pelanggan',
    hintText: 'Masukkan nama pelanggan',
    border: OutlineInputBorder(),
  ),
)
```

> *[Simulasi TextField: input "Stevi" dengan keterangan `Nilai input: "Stevi"`]*

Beberapa property penting pada TextField:

| Property | Fungsi |
|---|---|
| `controller` | Mengakses dan mengelola isi input |
| `decoration` | Mengatur tampilan input |
| `keyboardType` | Menentukan jenis keyboard |
| `obscureText` | Menyembunyikan teks |
| `maxLines` | Menentukan jumlah baris |
| `maxLength` | Membatasi jumlah karakter |
| `readOnly` | Menjadikan input hanya dapat dibaca |
| `enabled` | Mengaktifkan atau menonaktifkan input |
| `onChanged` | Menangani perubahan input |
| `onSubmitted` | Menangani pengiriman input melalui keyboard |

---

### InputDecoration

`InputDecoration` digunakan untuk mengatur tampilan input agar lebih informatif dan menarik.

```dart
TextField(
  decoration: InputDecoration(
    labelText: 'Nomor WhatsApp',
    hintText: '081234567890',
    prefixIcon: const Icon(Icons.phone),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
)
```

> *[Hasil: input "Nomor WhatsApp" dengan ikon telepon dan hint 081234567890]*

| Property | Fungsi |
|---|---|
| `labelText` | Label input |
| `hintText` | Petunjuk pengisian |
| `helperText` | Informasi tambahan |
| `prefixIcon` | Icon di bagian awal |
| `suffixIcon` | Icon di bagian akhir |
| `border` | Garis batas input |
| `filled` | Mengaktifkan warna background |
| `fillColor` | Warna background |
| `errorText` | Pesan kesalahan input |

---

### TextEditingController

`TextEditingController` digunakan untuk membaca, mengubah, dan menghapus isi input.

**Membuat controller**

```dart
final namaController = TextEditingController();
```

**Menghubungkan controller dengan TextField**

```dart
TextField(
  controller: namaController,
  decoration: const InputDecoration(
    labelText: 'Nama Pelanggan',
  ),
)
```

**Membaca nilai input**

```dart
String nama = namaController.text;
print(nama);
```

**Memberikan nilai awal**

```dart
final namaController =
    TextEditingController(text: 'Nadia Putri');
```

**Mengubah nilai input**

```dart
namaController.text = 'Stevi Ema W';
```

**Menghapus controller dari memori**

Controller harus dilepaskan ketika halaman tidak digunakan lagi dengan method `dispose()`.

```dart
@override
void dispose() {
  namaController.dispose();
  super.dispose();
}
```

---

### Keyboard Type

Jenis keyboard dapat disesuaikan dengan data yang akan dimasukkan.

```dart
TextField(
  keyboardType: TextInputType.phone,
)
```

| Keyboard Type | Penggunaan |
|---|---|
| `TextInputType.text` | Nama pelanggan |
| `TextInputType.phone` | Nomor telepon |
| `TextInputType.emailAddress` | Email |
| `TextInputType.number` | Jumlah barang |
| `TextInputType.numberWithOptions(decimal: true)` | Berat laundry |
| `TextInputType.multiline` | Alamat dan catatan |

Perlu dipahami bahwa `keyboardType` hanya memberikan saran jenis keyboard kepada sistem operasi. Property tersebut tidak otomatis menjamin bahwa input pengguna valid.

---

### Input Formatter

`InputFormatter` digunakan untuk membatasi karakter yang dapat dimasukkan pengguna.

Import:

```dart
import 'package:flutter/services.dart';
```

Contoh membatasi input agar hanya menerima angka:

```dart
TextField(
  keyboardType: TextInputType.phone,
  inputFormatters: [
    FilteringTextInputFormatter.digitsOnly,
  ],
)
```

Contoh membatasi panjang input:

```dart
TextField(
  inputFormatters: [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(15),
  ],
)
```

Pada SmartLaundry, pembatasan input dapat digunakan untuk nomor WhatsApp, jumlah barang, dan nominal pembayaran.

Nomor WhatsApp tetap sebaiknya disimpan menggunakan `String`, bukan `int`, karena nomor tersebut dapat diawali angka nol dan tidak digunakan dalam operasi aritmetika.

---

### TextField dan TextFormField

| Aspek | TextField | TextFormField |
|---|---|---|
| Input teks | Ya | Ya |
| TextEditingController | Ya | Ya |
| InputDecoration | Ya | Ya |
| Event onChanged | Ya | Ya |
| Validator bawaan | Tidak | Ya |
| Integrasi dengan Form | Tidak langsung | Ya |
| Contoh penggunaan | Pencarian pelanggan | Form tambah pelanggan |

Contoh penggunaan `TextField`:

```dart
TextField(
  decoration: const InputDecoration(
    hintText: 'Cari pelanggan',
  ),
)
```

Contoh penggunaan `TextFormField`:

```dart
TextFormField(
  decoration: const InputDecoration(
    labelText: 'Nama Pelanggan',
  ),
  validator: (value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama wajib diisi';
    }

    return null;
  },
)
```

Jika input tidak valid, validator mengembalikan pesan kesalahan. Jika input valid, validator mengembalikan `null`.

---

### Form dan GlobalKey

`Form` digunakan untuk mengelompokkan beberapa input agar dapat dikelola dan divalidasi bersama-sama.

Struktur form pelanggan:

```text
Form
 └── Column
      ├── TextFormField (Nama)
      ├── TextFormField (WhatsApp)
      ├── TextFormField (Alamat)
      └── Tombol Validasi / Simpan
```

**Membuat GlobalKey**

```dart
final formKey = GlobalKey<FormState>();
```

**Menghubungkan dengan Form**

```dart
Form(
  key: formKey,
  child: Column(
    children: [
      TextFormField(),
      TextFormField(),
    ],
  ),
)
```

**Memvalidasi form**

```dart
if (formKey.currentState!.validate()) {
  print('Data valid');
} else {
  print('Data tidak valid');
}
```

Method `validate()` akan menjalankan validator pada seluruh field yang terdaftar di dalam form.

---

### Validasi Input

Validasi merupakan proses memastikan bahwa data yang dimasukkan pengguna sesuai dengan aturan sistem.

Pada SmartLaundry, aturan validasi yang digunakan untuk praktikum adalah:

| Input | Ketentuan |
|---|---|
| Nama pelanggan | Wajib diisi, minimal 3 karakter |
| Nomor WhatsApp | Wajib untuk pelanggan baru, 10–15 digit |
| Alamat | Opsional |
| Berat laundry | Lebih besar dari nol |
| Diskon | Tidak melebihi subtotal |
| Pembayaran | Tidak boleh bernilai negatif |

> Tiga aturan terakhir akan diimplementasikan pada modul selanjutnya.

**1. Validasi nama pelanggan**

```dart
validator: (value) {
  if (value == null || value.trim().isEmpty) {
    return 'Nama pelanggan wajib diisi';
  }

  if (value.trim().length < 3) {
    return 'Nama minimal 3 karakter';
  }

  return null;
},
```

**2. Validasi nomor WhatsApp**

```dart
validator: (value) {
  if (value == null || value.trim().isEmpty) {
    return 'Nomor WhatsApp wajib diisi';
  }

  if (!RegExp(r'^\d{10,15}$').hasMatch(value)) {
    return 'Nomor harus terdiri dari 10–15 digit';
  }

  return null;
},
```

`RegExp` merupakan regular expression yang digunakan untuk memeriksa pola suatu teks.

Validasi tersebut hanya memeriksa format sederhana untuk kebutuhan praktikum, bukan memastikan nomor benar-benar terdaftar di WhatsApp.

**3. Validasi otomatis**

```dart
autovalidateMode:
    AutovalidateMode.onUserInteraction,
```

Dengan property tersebut, pesan validasi dapat diperbarui setelah pengguna berinteraksi dengan form.

> *[Contoh simulasi Form Validation SmartLaundry: nama "S" menampilkan "Nama minimal 3 karakter"; nomor "08" menampilkan "Nomor harus terdiri dari 10–15 digit"; tombol Gunakan Pelanggan menampilkan "Periksa kembali input yang belum valid."; terdapat tombol Reset Form]*

---

### Event Handling

Event handling merupakan proses menangani suatu kejadian atau interaksi yang dilakukan pengguna terhadap aplikasi.

Contoh event pada SmartLaundry:

| Event | Aksi Program |
|---|---|
| Tombol Masuk ditekan | Validasi login |
| Input pencarian berubah | Filter pelanggan |
| Pelanggan dipilih | Mengirim data pelanggan |
| Tombol tambah ditekan | Membuka form pelanggan |
| Tombol simpan ditekan | Validasi data |
| Checkbox dipilih | Mengubah nilai boolean |
| Metode pembayaran dipilih | Mengubah pilihan pembayaran |

#### onPressed

Digunakan untuk menangani aksi ketika tombol ditekan.

```dart
ElevatedButton(
  onPressed: () {
    print('Tombol ditekan');
  },
  child: const Text('Simpan'),
)
```

#### onTap

Digunakan untuk menangani aksi sentuhan, misalnya ketika pengguna memilih pelanggan.

```dart
ListTile(
  title: const Text('Nadia Putri'),
  onTap: () {
    print('Nadia Putri dipilih');
  },
)
```

#### onChanged

Digunakan untuk menangani perubahan nilai input.

```dart
TextField(
  onChanged: (value) {
    print('Pencarian: $value');
  },
)
```

#### onSubmitted

Dijalankan ketika pengguna mengirimkan input melalui keyboard.

```dart
TextField(
  onSubmitted: (value) {
    print('Input selesai: $value');
  },
)
```

---

### Callback Function

Callback merupakan function yang diberikan kepada bagian program lain untuk dijalankan ketika suatu kondisi atau event terjadi.

Konsep callback berkaitan dengan materi function pada Modul 4.

Contoh:

```dart
void simpanData() {
  print('Data pelanggan disimpan');
}
```

Kemudian function tersebut dihubungkan dengan tombol:

```dart
ElevatedButton(
  onPressed: simpanData,
  child: const Text('Simpan'),
)
```

Perhatikan perbedaan berikut:

```dart
onPressed: simpanData
```

Memberikan referensi function agar dipanggil ketika tombol ditekan.

```dart
onPressed: simpanData()
```

Memanggil function saat ekspresi dievaluasi. Jika `simpanData()` menghasilkan `void`, kode tersebut tidak sesuai dengan tipe callback `onPressed`.

Alternatif menggunakan anonymous function:

```dart
onPressed: () {
  simpanData();
},
```

---

### Pencarian Data Menggunakan Collection

Pada fitur pilih pelanggan, pengguna dapat mencari berdasarkan nama atau nomor WhatsApp.

Contoh data:

```dart
List<String> pelanggan = [
  'Nadia Putri',
  'Budi Santoso',
  'Siti Amelia',
];
```

Untuk melakukan filter, gunakan method `where()`.

```dart
String keyword = 'nadia';

List<String> hasil = pelanggan.where((nama) {
  return nama.toLowerCase().contains(
    keyword.toLowerCase(),
  );
}).toList();
```

Hasil:

```text
[Nadia Putri]
```

**Penjelasan**

| Method | Fungsi |
|---|---|
| `where()` | Memilih elemen berdasarkan kondisi |
| `toLowerCase()` | Mengubah teks menjadi huruf kecil |
| `contains()` | Memeriksa keberadaan teks tertentu |
| `toList()` | Mengubah hasil iterable menjadi List |

> *[Simulasi Pencarian Pelanggan: kata kunci "nad" → "1 pelanggan ditemukan" → Nadia Putri, 081200001234]*

Materi ini merupakan implementasi nyata collection, function, dan percabangan yang telah dipelajari pada Modul 3 dan 4.

---

### Navigation pada Flutter

Navigation merupakan proses berpindah dari satu halaman ke halaman lainnya.

Flutter menggunakan konsep **route**, yaitu representasi halaman yang dikelola oleh Navigator.

Contoh alur navigasi SmartLaundry:

```text
Dashboard
   ↓
Pilih Pelanggan
   ↓
Tambah Pelanggan
   ↓
Kembali dengan data pelanggan
```

*Navigator mengelola perpindahan route.*

#### Navigation Stack

Flutter mengelola route menggunakan konsep stack atau tumpukan.

Ketika halaman baru dibuka, route baru ditempatkan di atas route sebelumnya. Ketika pengguna kembali, route paling atas dikeluarkan dari stack.

> *[Simulasi Navigation Stack: setelah **Push**, route paling atas adalah "Pilih Pelanggan" di atas "Dashboard" (dasar stack); setelah **Pop**, halaman aktif kembali ke "Dashboard"]*

#### Navigator.push()

Digunakan untuk membuka halaman baru tanpa menghapus halaman sebelumnya.

```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) =>
        const CustomerScreen(),
  ),
);
```

Contoh penggunaan pada tombol Transaksi Baru:

```dart
ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const CustomerScreen(),
      ),
    );
  },
  child: const Text('Transaksi Baru'),
)
```

#### Navigator.pop()

Digunakan untuk menutup halaman aktif dan kembali ke halaman sebelumnya.

```dart
Navigator.pop(context);
```

Contoh:

```dart
IconButton(
  icon: const Icon(Icons.arrow_back),
  onPressed: () {
    Navigator.pop(context);
  },
)
```

#### Jenis-Jenis Navigation

| Method | Fungsi |
|---|---|
| `Navigator.push()` | Membuka halaman baru |
| `Navigator.pop()` | Menutup halaman aktif |
| `Navigator.pushReplacement()` | Menggantikan halaman aktif |
| `Navigator.pushAndRemoveUntil()` | Membuka halaman baru sekaligus menghapus route sesuai kondisi |
| `Navigator.pushNamed()` | Membuka route berdasarkan nama |

Contoh `pushReplacement()`:

```dart
Navigator.pushReplacement(
  context,
  MaterialPageRoute(
    builder: (context) =>
        const DashboardScreen(role: 'Owner'),
  ),
);
```

Contoh logout:

```dart
Navigator.pushAndRemoveUntil(
  context,
  MaterialPageRoute(
    builder: (context) => const LoginScreen(),
  ),
  (route) => false,
);
```

Dengan pendekatan logout tersebut, route sebelumnya dihapus sehingga pengguna tidak dapat kembali ke dashboard hanya dengan menekan tombol back.

Untuk aplikasi produksi, penghapusan route harus disertai penghapusan session atau token, yang akan dipelajari pada modul autentikasi.

#### Named Route

Named route memungkinkan halaman diberi nama tertentu.

Contoh konfigurasi:

```dart
MaterialApp(
  initialRoute: '/',
  routes: {
    '/': (context) => const WelcomeScreen(),
    '/login': (context) => const LoginScreen(),
  },
)
```

Membuka halaman:

```dart
Navigator.pushNamed(context, '/login');
```

Pada praktikum SmartLaundry kali ini, kita tetap menggunakan `MaterialPageRoute` karena lebih mudah untuk memperkenalkan pengiriman object melalui constructor.

---

### Mengirim Data Antarhalaman

Misalnya pengguna memilih pelanggan bernama Nadia Putri. Data tersebut harus dikirim ke halaman Transaksi Baru.

**Membuat parameter pada halaman tujuan**

```dart
class TransactionScreen extends StatelessWidget {
  final String namaPelanggan;

  const TransactionScreen({
    super.key,
    required this.namaPelanggan,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaksi Baru'),
      ),
      body: Center(
        child: Text(namaPelanggan),
      ),
    );
  }
}
```

**Mengirim data**

```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const TransactionScreen(
      namaPelanggan: 'Nadia Putri',
    ),
  ),
);
```

Data juga dapat dikirim dalam bentuk object dari sebuah class.

---

### Mengembalikan Data Antarhalaman

Navigation tidak hanya digunakan untuk mengirim data ke halaman berikutnya, tetapi juga dapat mengembalikan hasil ke halaman sebelumnya.

Contohnya, halaman Tambah Pelanggan mengembalikan object pelanggan yang baru dibuat.

```dart
Navigator.pop(context, pelangganBaru);
```

Halaman sebelumnya menerima hasil:

```dart
final hasil = await Navigator.push<Pelanggan>(
  context,
  MaterialPageRoute(
    builder: (context) =>
        const AddCustomerScreen(),
  ),
);
```

Kemudian:

```dart
if (hasil != null) {
  setState(() {
    daftarPelanggan.add(hasil);
  });
}
```

```text
Pilih Pelanggan  ── push() ──▶  Tambah Pelanggan
                 ◀── pop(context, pelangganBaru) ──
```

Apabila pengguna menekan tombol kembali tanpa menyimpan data, hasil navigasi dapat bernilai `null`. Oleh karena itu, program perlu memeriksa hasil sebelum menggunakannya.

Keyword `async` dan `await` pada contoh tersebut digunakan sebagai pengantar. Pembahasan asynchronous programming secara mendalam akan dilakukan pada Modul 11.

---

# BAGIAN 2
# PERTEMUAN 18 – PRAKTIKUM

## PRAKTIKUM 1 – PERSIAPAN STRUKTUR PROJECT

Lanjutkan project SmartLaundry dari Modul 8. Tambahkan folder `models` dan beberapa file baru.

```text
lib/
├── main.dart
│
├── models/
│   └── pelanggan.dart                [BARU]
│
├── screens/
│   ├── welcome_screen.dart
│   ├── login_screen.dart
│   ├── dashboard_screen.dart
│   ├── owner_dashboard.dart
│   ├── staff_dashboard.dart
│   ├── profile_screen.dart
│   ├── customer_screen.dart          [BARU]
│   ├── add_customer_screen.dart      [BARU]
│   └── transaction_screen.dart       [BARU]
│
├── widgets/
│   ├── dashboard_header.dart
│   ├── summary_card.dart
│   ├── transaction_card.dart
│   └── customer_card.dart            [BARU]
│
└── theme/
    └── app_theme.dart
```

Tidak diperlukan package eksternal pada praktikum utama Modul 9.

> **Tugas:** Screenshot struktur project Smart Laundry yang kamu buat! Pastikan sama dengan contoh di atas.

---

## PRAKTIKUM 2 – MEMBUAT MODEL PELANGGAN

Sebelum membuat antarmuka, tentukan terlebih dahulu struktur data pelanggan.

| Property | Tipe Data | Keterangan |
|---|---|---|
| `id` | `String` | Identitas unik pelanggan |
| `nama` | `String` | Nama pelanggan |
| `nomorWhatsApp` | `String` | Nomor WhatsApp |
| `alamat` | `String?` | Alamat yang boleh kosong |

Buat file: `lib/models/pelanggan.dart`

Kemudian tambahkan baris kode berikut:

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
}
```

Model tersebut merupakan implementasi materi OOP pada Modul 5 dan null safety pada Modul 6.

Contoh membuat object:

```dart
const Pelanggan pelanggan = Pelanggan(
  id: 'P001',
  nama: 'Nadia Putri',
  nomorWhatsApp: '081200001234',
  alamat: 'Jl. Melati No. 10',
);
```

---

## PRAKTIKUM 3 – MEMBUAT REUSABLE CUSTOMER CARD

Berdasarkan referensi desain SmartLaundry, setiap pelanggan memiliki kartu yang berisi avatar, nama, nomor WhatsApp, dan icon navigasi.

> *[Gambar: tiga kartu pelanggan – Nadia Putri (0812 0000 1234), Budi Santoso (0813 2222 4567), Pelanggan Umum (Tanpa nomor WhatsApp)]*

Buat file: `lib/widgets/customer_card.dart`

Kemudian implementasikan baris kode berikut:

```dart
import 'package:flutter/material.dart';

import '../models/pelanggan.dart';
import '../theme/app_theme.dart';

class CustomerCard extends StatelessWidget {
  final Pelanggan pelanggan;
  final VoidCallback onTap;

  const CustomerCard({
    super.key,
    required this.pelanggan,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(
          color: AppTheme.border,
        ),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: Colors.blue.shade50,
          child: const Icon(
            Icons.person,
            color: AppTheme.primary,
          ),
        ),
        title: Text(
          pelanggan.nama,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(pelanggan.kontak),
        trailing: const Icon(
          Icons.chevron_right,
        ),
        onTap: onTap,
      ),
    );
  }
}
```

Property berikut merupakan callback:

```dart
final VoidCallback onTap;
```

Artinya, aksi ketika kartu pelanggan ditekan ditentukan oleh halaman yang menggunakan widget tersebut.

---

## PRAKTIKUM 4 – MEMBUAT HALAMAN TAMBAH PELANGGAN

Buat file: `lib/screens/add_customer_screen.dart`

Isikan baris kode berikut:

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/pelanggan.dart';

class AddCustomerScreen extends StatefulWidget {
  const AddCustomerScreen({super.key});

  @override
  State<AddCustomerScreen> createState() =>
      _AddCustomerScreenState();
}

class _AddCustomerScreenState
    extends State<AddCustomerScreen> {

  final _formKey = GlobalKey<FormState>();

  final _namaController =
      TextEditingController();

  final _whatsappController =
      TextEditingController();

  final _alamatController =
      TextEditingController();

  void simpanPelanggan() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final alamat =
        _alamatController.text.trim();

    final pelangganBaru = Pelanggan(
      id: DateTime.now()
          .microsecondsSinceEpoch
          .toString(),

      nama: _namaController.text.trim(),

      nomorWhatsApp:
          _whatsappController.text.trim(),

      alamat: alamat.isEmpty ? null : alamat,
    );

    Navigator.pop(context, pelangganBaru);
  }

  @override
  void dispose() {
    _namaController.dispose();
    _whatsappController.dispose();
    _alamatController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Pelanggan'),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Form(
            key: _formKey,

            autovalidateMode:
                AutovalidateMode.onUserInteraction,

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                const Text(
                  'Nama pelanggan',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _namaController,

                  textCapitalization:
                      TextCapitalization.words,

                  textInputAction:
                      TextInputAction.next,

                  decoration: const InputDecoration(
                    hintText: 'Nama pelanggan',
                    prefixIcon: Icon(Icons.person),
                  ),

                  validator: (value) {
                    if (value == null ||
                        value.trim().isEmpty) {
                      return 'Nama wajib diisi';
                    }

                    if (value.trim().length < 3) {
                      return 'Nama minimal 3 karakter';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 24),

                const Text(
                  'Nomor WhatsApp',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _whatsappController,

                  keyboardType:
                      TextInputType.phone,

                  textInputAction:
                      TextInputAction.next,

                  inputFormatters: [
                    FilteringTextInputFormatter
                        .digitsOnly,

                    LengthLimitingTextInputFormatter(
                      15,
                    ),
                  ],

                  decoration: const InputDecoration(
                    hintText: '081234567890',
                    prefixIcon: Icon(Icons.phone),
                  ),

                  validator: (value) {
                    if (value == null ||
                        value.isEmpty) {
                      return 'Nomor WhatsApp wajib diisi';
                    }

                    if (!RegExp(r'^\d{10,15}$')
                        .hasMatch(value)) {
                      return 'Nomor harus 10–15 digit';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 24),

                const Text(
                  'Alamat (Opsional)',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _alamatController,

                  keyboardType:
                      TextInputType.multiline,

                  maxLines: 4,

                  decoration: const InputDecoration(
                    hintText:
                        'Masukkan alamat pelanggan',
                    prefixIcon:
                        Icon(Icons.location_on_outlined),
                  ),
                ),

                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.all(14),

                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius:
                        BorderRadius.circular(12),
                  ),

                  child: const Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.blue,
                      ),

                      SizedBox(width: 12),

                      Expanded(
                        child: Text(
                          'Data pelanggan akan digunakan '
                          'untuk transaksi laundry.',
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,

                  child: ElevatedButton(
                    onPressed: simpanPelanggan,

                    child: const Text(
                      'Gunakan Pelanggan',
                    ),
                  ),
                ),
              ],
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
| `_formKey` | Mengakses dan memvalidasi form |
| `_namaController` | Mengambil nama pelanggan |
| `_whatsappController` | Mengambil nomor WhatsApp |
| `_alamatController` | Mengambil alamat pelanggan |
| `validator` | Memeriksa validitas input |
| `inputFormatters` | Membatasi karakter input |
| `simpanPelanggan()` | Membentuk object pelanggan |
| `Navigator.pop()` | Mengembalikan object pelanggan |
| `dispose()` | Melepaskan resource controller |

ID berdasarkan waktu pada contoh ini hanya digunakan sebagai identitas sementara untuk praktikum, bukan sebagai rancangan ID database produksi.

---

## PRAKTIKUM 5 – MEMBUAT HALAMAN PILIH PELANGGAN

Buat file: `lib/screens/customer_screen.dart`

Isikan baris kode berikut:

```dart
import 'package:flutter/material.dart';

import '../models/pelanggan.dart';
import '../widgets/customer_card.dart';

import 'add_customer_screen.dart';

class CustomerScreen extends StatefulWidget {
  final List<Pelanggan> daftarPelanggan;

  const CustomerScreen({
    super.key,
    required this.daftarPelanggan,
  });

  @override
  State<CustomerScreen> createState() =>
      _CustomerScreenState();
}

class _CustomerScreenState
    extends State<CustomerScreen> {

  String keyword = '';

  List<Pelanggan> get hasilPencarian {
    final pencarian =
        keyword.trim().toLowerCase();

    return widget.daftarPelanggan.where((item) {
      return item.nama
              .toLowerCase()
              .contains(pencarian) ||

          item.nomorWhatsApp
              .contains(pencarian);
    }).toList();
  }

  Future<void> tambahPelanggan() async {
    final pelangganBaru =
        await Navigator.push<Pelanggan>(
      context,

      MaterialPageRoute(
        builder: (context) =>
            const AddCustomerScreen(),
      ),
    );

    if (!mounted || pelangganBaru == null) {
      return;
    }

    setState(() {
      widget.daftarPelanggan.add(pelangganBaru);
    });

    Navigator.pop(context, pelangganBaru);
  }

  void pilihPelanggan(Pelanggan pelanggan) {
    Navigator.pop(context, pelanggan);
  }

  @override
  Widget build(BuildContext context) {
    final daftar = hasilPencarian;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Pelanggan'),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              const Text(
                'Pilih Pelanggan',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                decoration: const InputDecoration(
                  hintText:
                      'Cari nama atau nomor WhatsApp',

                  prefixIcon: Icon(Icons.search),
                ),

                onChanged: (value) {
                  setState(() {
                    keyword = value;
                  });
                },
              ),

              const SizedBox(height: 16),

              if (daftar.isEmpty)
                const Expanded(
                  child: Center(
                    child: Text(
                      'Pelanggan tidak ditemukan',
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    itemCount: daftar.length,

                    separatorBuilder: (_, _) {
                      return const SizedBox(
                        height: 8,
                      );
                    },

                    itemBuilder: (context, index) {
                      final pelanggan = daftar[index];

                      return CustomerCard(
                        pelanggan: pelanggan,

                        onTap: () {
                          pilihPelanggan(pelanggan);
                        },
                      );
                    },
                  ),
                ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,

                child: ElevatedButton.icon(
                  onPressed: tambahPelanggan,

                  icon: const Icon(Icons.add),

                  label: const Text(
                    'Tambah Pelanggan',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

**Analisis pencarian**

Bagian berikut menangani perubahan input:

```dart
onChanged: (value) {
  setState(() {
    keyword = value;
  });
},
```

Ketika pengguna mengetik, state `keyword` berubah. Flutter membangun kembali tampilan dan menampilkan hasil pencarian yang sesuai.

**Analisis penambahan pelanggan**

```dart
final pelangganBaru =
    await Navigator.push<Pelanggan>(...);
```

Program menunggu hasil dari halaman Tambah Pelanggan. Setelah data diterima:

```dart
widget.daftarPelanggan.add(pelangganBaru);
Navigator.pop(context, pelangganBaru);
```

Pelanggan dimasukkan ke daftar sementara, kemudian langsung dipilih untuk transaksi sesuai alur desain SmartLaundry.

Penggunaan `mounted` memastikan halaman masih aktif setelah proses menunggu hasil navigasi.

---

## PRAKTIKUM 6 – MEMBUAT HALAMAN TRANSAKSI BARU

Pada Modul 9, halaman ini belum melakukan pencatatan transaksi secara penuh. Targetnya adalah memastikan bahwa data pelanggan yang dipilih dapat diterima dan ditampilkan pada halaman berikutnya.

Buat file: `lib/screens/transaction_screen.dart`

Isikan baris kode berikut:

```dart
import 'package:flutter/material.dart';

import '../models/pelanggan.dart';
import '../widgets/customer_card.dart';

import 'customer_screen.dart';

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

class _TransactionScreenState
    extends State<TransactionScreen> {

  late Pelanggan pelanggan;

  @override
  void initState() {
    super.initState();

    pelanggan = widget.pelanggan;
  }

  Future<void> ubahPelanggan() async {
    final hasil =
        await Navigator.push<Pelanggan>(
      context,

      MaterialPageRoute(
        builder: (context) => CustomerScreen(
          daftarPelanggan:
              widget.daftarPelanggan,
        ),
      ),
    );

    if (!mounted || hasil == null) return;

    setState(() {
      pelanggan = hasil;
    });
  }

  @override
  Widget build(BuildContext context) {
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

              const SizedBox(height: 16),

              const Card(
                child: SizedBox(
                  width: double.infinity,
                  height: 150,

                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center,

                    children: [
                      Icon(
                        Icons.local_laundry_service,
                        color: Colors.blue,
                        size: 48,
                      ),

                      SizedBox(height: 12),

                      Text('Belum ada layanan'),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,

                child: OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Fitur layanan dikembangkan '
                          'pada Modul 10',
                        ),
                      ),
                    );
                  },

                  icon: const Icon(Icons.add),

                  label: const Text(
                    'Tambah Layanan',
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),

                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,

                    children: [
                      Text('Subtotal'),

                      Text(
                        'Rp0',
                        style: TextStyle(
                          fontSize: 22,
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

      bottomNavigationBar: const SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),

          child: ElevatedButton(
            onPressed: null,
            child: Text('Lanjut Pembayaran'),
          ),
        ),
      ),
    );
  }
}
```

**Konsep baru: `initState()`**

`initState()` merupakan method lifecycle pada `State` yang dijalankan satu kali ketika object state diinisialisasi.

```dart
@override
void initState() {
  super.initState();

  pelanggan = widget.pelanggan;
}
```

Pada contoh tersebut, data pelanggan yang dikirim melalui constructor digunakan sebagai nilai awal state.

**Konsep baru: `late`**

Keyword `late` digunakan untuk mendeklarasikan variabel non-nullable yang akan diinisialisasi setelah deklarasinya, sebelum variabel tersebut digunakan.

```dart
late Pelanggan pelanggan;
```

Pada contoh praktikum, inisialisasinya dilakukan dalam `initState()`.

---

## PRAKTIKUM 7 – MENGHUBUNGKAN DASHBOARD DENGAN PELANGGAN

Pada Modul 8, tombol Transaksi Baru masih berupa placeholder. Sekarang, kita akan menghubungkan tombol tersebut ke halaman Pilih Pelanggan.

### 1. Menyiapkan data pelanggan sementara

Pada class `_DashboardScreenState` dalam file `dashboard_screen.dart`, tambahkan:

```dart
final List<Pelanggan> daftarPelanggan = [
  const Pelanggan(
    id: 'P001',
    nama: 'Nadia Putri',
    nomorWhatsApp: '081200001234',
  ),

  const Pelanggan(
    id: 'P002',
    nama: 'Budi Santoso',
    nomorWhatsApp: '081322224567',
  ),

  const Pelanggan(
    id: 'P003',
    nama: 'Siti Amelia',
    nomorWhatsApp: '081377778888',
  ),

  const Pelanggan(
    id: 'UMUM',
    nama: 'Pelanggan Umum',
    nomorWhatsApp: '',
  ),
];
```

Tambahkan import berikut pada `dashboard_screen.dart`:

```dart
import '../models/pelanggan.dart';

import 'customer_screen.dart';
import 'transaction_screen.dart';
```

### 2. Membuat function transaksi baru

Masih di dalam `_DashboardScreenState`, tambahkan:

```dart
Future<void> transaksiBaru() async {
  final pelanggan =
      await Navigator.push<Pelanggan>(
    context,

    MaterialPageRoute(
      builder: (context) => CustomerScreen(
        daftarPelanggan: daftarPelanggan,
      ),
    ),
  );

  if (!mounted || pelanggan == null) {
    return;
  }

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

### 3. Modifikasi OwnerDashboard

Tambahkan property callback dan sesuaikan constructor:

```dart
class OwnerDashboard extends StatelessWidget {
  final VoidCallback onTransaksiBaru;

  const OwnerDashboard({
    super.key,
    required this.onTransaksiBaru,
  });

  // Method build tetap menggunakan
  // layout dari Modul 8.
}
```

Ubah tombol Transaksi Baru:

```dart
ElevatedButton.icon(
  onPressed: onTransaksiBaru,

  icon: const Icon(Icons.add),

  label: const Text('Transaksi Baru'),
)
```

Lakukan perubahan yang sama pada `StaffDashboard`.

```dart
class StaffDashboard extends StatelessWidget {
  final VoidCallback onTransaksiBaru;

  const StaffDashboard({
    super.key,
    required this.onTransaksiBaru,
  });

  // Property dan method lain tetap.
}
```

### 4. Menghubungkan callback

Pada daftar `pages` di dalam `DashboardScreen`, ubah pemanggilan dashboard menjadi:

```dart
isOwner
    ? OwnerDashboard(
        onTransaksiBaru: transaksiBaru,
      )
    : StaffDashboard(
        onTransaksiBaru: transaksiBaru,
      ),
```

Dengan pendekatan ini, data pelanggan dikelola pada `DashboardScreen`. `OwnerDashboard` dan `StaffDashboard` hanya bertanggung jawab menampilkan UI dan meneruskan event tombol.

Daftar tersebut tetap tersedia selama object state `DashboardScreen` masih hidup. Ketika aplikasi dimulai ulang atau state dashboard dibuat ulang, data tambahan dapat hilang karena belum disimpan dalam database.

---

## PENGAYAAN MATERI (TAMBAHAN)

### Checkbox dan Switch

Checkbox digunakan untuk menerima pilihan dengan nilai boolean.

Contoh penerapan pada SmartLaundry untuk layanan antar-jemput:

```dart
bool antarJemput = false;

CheckboxListTile(
  title: const Text('Layanan Antar Jemput'),

  value: antarJemput,

  onChanged: (value) {
    setState(() {
      antarJemput = value ?? false;
    });
  },
)
```

Contoh menggunakan `SwitchListTile`:

```dart
SwitchListTile(
  title: const Text('Notifikasi WhatsApp'),

  value: notifikasi,

  onChanged: (value) {
    setState(() {
      notifikasi = value;
    });
  },
)
```

> *[Hasil: "Layanan antar jemput" (`antarJemput = false` → `true`) dan "Notifikasi WhatsApp" (`notifikasi = true`)]*

### DropdownButtonFormField

Dropdown digunakan untuk memilih satu data dari beberapa pilihan.

Contoh pemilihan layanan SmartLaundry:

```dart
String? layanan;

DropdownButtonFormField<String>(
  initialValue: layanan,

  decoration: const InputDecoration(
    labelText: 'Jenis Layanan',
  ),

  items: const [
    DropdownMenuItem(
      value: 'Cuci Setrika',
      child: Text('Cuci Setrika'),
    ),

    DropdownMenuItem(
      value: 'Cuci Kering',
      child: Text('Cuci Kering'),
    ),

    DropdownMenuItem(
      value: 'Setrika Saja',
      child: Text('Setrika Saja'),
    ),
  ],

  onChanged: (value) {
    setState(() {
      layanan = value;
    });
  },

  validator: (value) {
    if (value == null) {
      return 'Pilih jenis layanan';
    }

    return null;
  },
)
```

> *[Hasil: dropdown "Jenis Layanan" dengan pilihan Cuci Setrika, Cuci Kering, Setrika Saja; contoh nilai terpilih "Cuci Kering"]*

Widget tersebut akan digunakan kembali ketika mahasiswa mengembangkan fitur layanan laundry pada Modul 10.

### DatePicker

Date picker digunakan untuk memilih tanggal, misalnya tanggal estimasi penyelesaian laundry.

```dart
DateTime? estimasiSelesai;

Future<void> pilihTanggal() async {
  final hariIni = DateTime.now();

  final hasil = await showDatePicker(
    context: context,
    initialDate: hariIni,
    firstDate: hariIni,
    lastDate: hariIni.add(
      const Duration(days: 365),
    ),
  );

  if (!mounted || hasil == null) return;

  setState(() {
    estimasiSelesai = hasil;
  });
}
```

> *[Hasil: field "Estimasi Selesai" menampilkan 12/04/26 – "Data tanggal dapat disimpan sebagai DateTime pada Flutter."]*

---

## LATIHAN

### Latihan 1 — Form Edit Profil

Lanjutkan halaman Profile SmartLaundry dari Modul 7. Buat form yang dapat mengubah nama pengguna, email, nomor telepon, dan nama laundry.

Ketentuan: gunakan `TextEditingController`, `Form`, `TextFormField`, validator, serta tombol Simpan. Ketika data berhasil diubah, tampilkan `SnackBar` berisi pesan bahwa profil berhasil diperbarui.

**Source code :**

**Output :**

### Latihan 2 — Filter Pelanggan

Tambahkan minimal sepuluh data pelanggan ke dalam `List<Pelanggan>`.

Buat pencarian berdasarkan:

- nama pelanggan;
- nomor WhatsApp;
- alamat pelanggan.

Pencarian nama dan alamat harus dapat dilakukan tanpa membedakan huruf besar dan huruf kecil. Jika hasil pencarian kosong, tampilkan icon dan pesan bahwa pelanggan tidak ditemukan.

**Source code :**

**Output :**

### Latihan 3 — Konfirmasi Pembatalan

Ketika pengguna telah mengisi form tetapi ingin membatalkan pengisian, tampilkan dialog konfirmasi.

> *[Contoh dialog: judul "Batalkan pengisian?", isi "Data pelanggan yang telah dimasukkan belum disimpan.", tombol "Lanjut Mengisi" dan "Batalkan"]*

Contoh menggunakan `AlertDialog`:

```dart
Future<bool> konfirmasiBatal() async {
  final hasil = await showDialog<bool>(
    context: context,

    builder: (dialogContext) {
      return AlertDialog(
        title: const Text(
          'Batalkan pengisian?',
        ),

        content: const Text(
          'Data pelanggan belum disimpan.',
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },
            child: const Text('Lanjut Mengisi'),
          ),

          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Batalkan'),
          ),
        ],
      );
    },
  );

  return hasil ?? false;
}
```

**Source code :**

**Output :**

---

## TUGAS MINGGU 16

### Tugas 1 – UI/UX Fitur Transaksi

Buat desain UI untuk halaman Transaksi sesuai dengan final project kamu masing-masing, kemudian implementasikan di Flutter!

**Source code :**

**Output :**

### Tugas 2 – Implementasikan pengolahan data untuk transaksi

Implementasikan *backend* untuk melakukan pengolahan data transaksi (seperti contoh kasus di SmartLaundry).

**Source code :**

**Output :**

---

## KUIS MINGGU 16

**1. Widget yang paling sesuai untuk membuat input dengan validator adalah....**
- A. Text
- B. TextField
- C. TextFormField
- D. ListTile

**2. Object yang digunakan untuk membaca isi input adalah....**
- A. TextEditingController
- B. GlobalKey
- C. Navigator
- D. BuildContext

**3. Method yang digunakan untuk memvalidasi seluruh field dalam Form adalah....**
- A. check()
- B. validate()
- C. verify()
- D. submit()

**4. Jika nilai input pada TextFormField valid, validator harus mengembalikan....**
- A. true
- B. false
- C. 0
- D. null

**5. Event yang digunakan untuk menangani perubahan nilai input secara langsung adalah....**
- A. onPressed
- B. onTap
- C. onChanged
- D. onDispose

**6. Method yang digunakan untuk membuka halaman baru adalah....**
- A. Navigator.push()
- B. Navigator.pop()
- C. Navigator.close()
- D. Navigator.dispose()

**7. Perhatikan kode berikut.**

```dart
Navigator.pop(context, pelanggan);
```

**Apa fungsi kode tersebut?**
- A. Menghapus pelanggan dari database
- B. Kembali ke halaman sebelumnya dengan mengirim data pelanggan
- C. Membuka halaman pelanggan baru
- D. Menghapus seluruh navigation stack

**8. Method collection yang digunakan untuk melakukan filter berdasarkan kondisi adalah....**
- A. add()
- B. remove()
- C. clear()
- D. where()

**9. Mengapa nomor WhatsApp sebaiknya menggunakan tipe String?**
- A. Karena nomor WhatsApp selalu bernilai null
- B. Karena String hanya dapat menyimpan angka
- C. Karena angka nol di awal perlu dipertahankan dan nomor tidak digunakan untuk aritmetika
- D. Karena int tidak dapat digunakan pada Flutter

**10. Method yang digunakan untuk melepaskan resource TextEditingController adalah....**
- A. dispose()
- B. build()
- C. initState()
- D. setState()

### Pertanyaan Diskusi

1. Apa perbedaan TextField dan TextFormField?
2. Mengapa TextEditingController diperlukan?
3. Apa yang terjadi jika controller tidak dilepaskan menggunakan `dispose()`?
4. Mengapa validasi input penting dalam sistem informasi?
5. Mengapa nomor WhatsApp lebih tepat menggunakan tipe data String?
6. Apa perbedaan `onPressed`, `onTap`, dan `onChanged`?
7. Apa hubungan callback dengan materi function pada Dart?
8. Bagaimana cara melakukan pencarian pelanggan menggunakan collection?
9. Apa perbedaan `Navigator.push()` dan `Navigator.pushReplacement()`?
10. Bagaimana cara mengembalikan object pelanggan ke halaman sebelumnya?
11. Mengapa hasil `Navigator.push()` dapat bernilai `null`?
12. Mengapa data pelanggan pada Modul 9 belum tersimpan secara permanen?

---

## RANGKUMAN MINGGU 9

Pada Modul 9 mahasiswa mempelajari cara mengembangkan proses yang lebih kompleks melalui project SmartLaundry.

| Konsep | Fungsi |
|---|---|
| `TextField` | Input teks sederhana |
| `TextFormField` | Input dengan dukungan validasi |
| `TextEditingController` | Mengelola nilai input |
| `Form` | Mengelompokkan input |
| `GlobalKey` | Mengakses state form |
| `Validator` | Memeriksa validitas input |
| `InputFormatter` | Membatasi karakter input |
| `onPressed` | Event tombol |
| `onTap` | Event sentuhan |
| `onChanged` | Event perubahan nilai |
| `Callback` | Function yang dijalankan pada suatu event |
| `Navigator.push()` | Membuka halaman baru |
| `Navigator.pop()` | Kembali ke halaman sebelumnya |
| `Passing Data` | Mengirim data antarhalaman |
| `Returning Data` | Mengembalikan hasil antarhalaman |

---

## REFERENSI

1. Flutter Team. (n.d.). *Flutter Documentation*. <https://docs.flutter.dev/>
2. Flutter Team. (n.d.). *Flutter Forms Cookbook*. <https://docs.flutter.dev/cookbook/forms>
3. Flutter Team. (n.d.). *Create and Style a Text Field*. <https://docs.flutter.dev/cookbook/forms/text-input>
4. Flutter Team. (n.d.). *Retrieve the Value of a Text Field*. <https://docs.flutter.dev/cookbook/forms/retrieve-input>
5. Flutter Team. (n.d.). *Build a Form with Validation*. <https://docs.flutter.dev/cookbook/forms/validation>
6. Flutter Team. (n.d.). *Handle Changes to a Text Field*. <https://docs.flutter.dev/cookbook/forms/text-field-changes>
7. Flutter Team. (n.d.). *Navigation and Routing*. <https://docs.flutter.dev/ui/navigation>
8. Flutter Team. (n.d.). *Navigate to a New Screen and Back*. <https://docs.flutter.dev/cookbook/navigation/navigation-basics>
9. Flutter Team. (n.d.). *Send Data to a New Screen*. <https://docs.flutter.dev/cookbook/navigation/passing-data>
10. Flutter Team. (n.d.). *Return Data from a Screen*. <https://docs.flutter.dev/cookbook/navigation/returning-data>
11. Dart Team. (n.d.). *Dart Language Documentation*. <https://dart.dev/language>
12. Windmill, E. (2020). *Flutter in Action*. Manning Publications.
13. Napoli, M. L. (2020). *Beginning Flutter: A Hands On Guide to App Development*. Wiley.