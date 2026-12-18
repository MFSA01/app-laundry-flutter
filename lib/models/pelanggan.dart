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
    return nomorWhatsApp.isEmpty ? 'Tanpa nomor WhatsApp' : nomorWhatsApp;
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
