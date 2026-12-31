import '../utils/payment_calculator.dart';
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
    return PaymentCalculator.subtotalItem(jumlah, harga);
  }
}
