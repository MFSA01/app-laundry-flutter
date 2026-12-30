class PaymentCalculator {
  static int subtotalItem(double jumlah, int harga) {
    if (!jumlah.isFinite || jumlah <= 0 || harga < 0) {
      throw ArgumentError('Jumlah atau harga tidak valid');
    }
    return (jumlah * harga).round();
  }

  static int total(int subtotal, int diskon) {
    if (subtotal < 0 || diskon < 0 || diskon > subtotal) {
      throw ArgumentError('Diskon tidak valid');
    }
    return subtotal - diskon;
  }

  static int sisa(int total, int dibayar) {
    if (total < 0 || dibayar < 0 || dibayar > total) {
      throw ArgumentError('Pembayaran tidak valid');
    }
    return total - dibayar;
  }

  static String statusPembayaran(int total, int dibayar) {
    if (sisa(total, dibayar) == 0) return 'Lunas';
    return dibayar == 0 ? 'Belum Bayar' : 'DP';
  }

  static int kembalian(int diterima, int nominal) => sisa(diterima, nominal);
}
