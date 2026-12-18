// ignore_for_file: avoid_print

import 'dart:convert';

class LayananLatihan {
  final String id;
  final String nama;
  final int harga;

  const LayananLatihan({
    required this.id,
    required this.nama,
    required this.harga,
  });

  factory LayananLatihan.fromJson(Map<String, dynamic> json) {
    return LayananLatihan(
      id: json['id'].toString(),
      nama: json['nama'] as String,
      harga: int.parse(json['harga'].toString()),
    );
  }
}

const String responseJson = '''
{
  "success": true,
  "data": [
    { "id": "L001", "nama": "Cuci Setrika", "harga": 8000 },
    { "id": "L002", "nama": "Cuci Kering", "harga": 6000 },
    { "id": "L003", "nama": "Setrika Saja", "harga": 5000 }
  ]
}
''';

void main() {
  final result = jsonDecode(responseJson) as Map<String, dynamic>;

  if (result['success'] != true) {
    print('Gagal mengambil data layanan');
    return;
  }

  final data = result['data'] as List<dynamic>;
  final daftarLayanan = data.map((item) {
    return LayananLatihan.fromJson(Map<String, dynamic>.from(item as Map));
  }).toList();

  print('=== Daftar Layanan ===');
  for (final layanan in daftarLayanan) {
    print('${layanan.id} - ${layanan.nama}: Rp${layanan.harga}');
  }

  final totalHarga = daftarLayanan.fold<int>(
    0,
    (total, layanan) => total + layanan.harga,
  );
  final rataRata = totalHarga / daftarLayanan.length;

  print('Rata-rata harga: Rp${rataRata.toStringAsFixed(2)}');
}
