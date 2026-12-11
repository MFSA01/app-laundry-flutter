import 'package:flutter/material.dart';

/// Satu jenis layanan laundry beserta tarifnya.
class Layanan {
  final String nama;
  final int harga;
  final String satuan;
  final IconData icon;

  const Layanan({
    required this.nama,
    required this.harga,
    required this.satuan,
    required this.icon,
  });

  /// Contoh: 8000 -> "Rp8.000 / kg".
  String get hargaLabel => '${_formatRupiah(harga)} / $satuan';

  static String _formatRupiah(int value) {
    final digits = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[i]);
    }
    return 'Rp$buffer';
  }
}

/// Koleksi layanan yang ditampilkan pada daftar layanan.
const List<Layanan> daftarLayanan = [
  Layanan(
    nama: 'Cuci Setrika',
    harga: 8000,
    satuan: 'kg',
    icon: Icons.iron,
  ),
  Layanan(
    nama: 'Cuci Kering',
    harga: 6000,
    satuan: 'kg',
    icon: Icons.checkroom,
  ),
  Layanan(
    nama: 'Setrika Saja',
    harga: 5000,
    satuan: 'kg',
    icon: Icons.checkroom,
  ),
  Layanan(
    nama: 'Bedcover',
    harga: 25000,
    satuan: 'pcs',
    icon: Icons.bed,
  ),
];
