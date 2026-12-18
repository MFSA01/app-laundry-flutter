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
