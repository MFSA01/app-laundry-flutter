import '../utils/payment_calculator.dart';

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

  static int _angka(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    return int.tryParse(value.toString()) ?? fallback;
  }

  factory Transaksi.fromJson(Map<String, dynamic> json) {
    final total = _angka(json['total']);
    final dibayar = _angka(json['dibayar']);

    return Transaksi(
      id: json['id']?.toString() ?? '',
      invoice: json['invoice']?.toString() ?? '',
      namaPelanggan: json['nama_pelanggan'] as String? ?? '',
      subtotal: _angka(json['subtotal'], fallback: total),
      diskon: _angka(json['diskon']),
      total: total,
      dibayar: dibayar,
      sisa: _angka(json['sisa'], fallback: total - dibayar),
      statusLaundry: json['status_laundry'] as String? ?? 'Diterima',
      statusPembayaran:
          json['status_pembayaran'] as String? ??
          PaymentCalculator.statusPembayaran(total, dibayar),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoice': invoice,
      'nama_pelanggan': namaPelanggan,
      'subtotal': subtotal,
      'diskon': diskon,
      'total': total,
      'dibayar': dibayar,
      'sisa': sisa,
      'status_laundry': statusLaundry,
      'status_pembayaran': statusPembayaran,
    };
  }
}
