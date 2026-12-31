import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry/utils/payment_calculator.dart';

void main() {
  test(
    '3,5 kg ? Rp8.000',
    () => expect(PaymentCalculator.subtotalItem(3.5, 8000), 28000),
  );
  test(
    'Total setelah diskon',
    () => expect(PaymentCalculator.total(43000, 3000), 40000),
  );
  test(
    'Sisa setelah DP',
    () => expect(PaymentCalculator.sisa(40000, 10000), 30000),
  );
  test(
    'Lunas',
    () => expect(PaymentCalculator.statusPembayaran(40000, 40000), 'Lunas'),
  );
  test(
    'Belum Bayar',
    () => expect(PaymentCalculator.statusPembayaran(40000, 0), 'Belum Bayar'),
  );
  test(
    'DP',
    () => expect(PaymentCalculator.statusPembayaran(40000, 10000), 'DP'),
  );
  test(
    'Diskon berlebih',
    () =>
        expect(() => PaymentCalculator.total(5000, 6000), throwsArgumentError),
  );
  test(
    'Pembayaran berlebih',
    () => expect(() => PaymentCalculator.sisa(5000, 6000), throwsArgumentError),
  );
  test(
    'Berat negatif',
    () => expect(
      () => PaymentCalculator.subtotalItem(-1, 8000),
      throwsArgumentError,
    ),
  );
  test(
    'Kembalian',
    () => expect(PaymentCalculator.kembalian(20000, 10000), 10000),
  );
}
