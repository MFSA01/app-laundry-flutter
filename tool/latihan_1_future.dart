// ignore_for_file: avoid_print

Future<String> ambilPelanggan() async {
  await Future.delayed(const Duration(seconds: 2));
  return 'Data pelanggan berhasil diambil';
}

Future<String> ambilLayanan() async {
  await Future.delayed(const Duration(seconds: 3));
  return 'Data layanan berhasil diambil';
}

Future<String> ambilTransaksi() async {
  await Future.delayed(const Duration(seconds: 1));
  return 'Data transaksi berhasil diambil';
}

Future<void> jalankanBerurutan() async {
  final stopwatch = Stopwatch()..start();

  final pelanggan = await ambilPelanggan();
  final layanan = await ambilLayanan();
  final transaksi = await ambilTransaksi();

  stopwatch.stop();

  print('=== Berurutan dengan await ===');
  print(pelanggan);
  print(layanan);
  print(transaksi);
  print('Total waktu: ${stopwatch.elapsedMilliseconds} ms');
}

Future<void> jalankanBersamaan() async {
  final stopwatch = Stopwatch()..start();

  final hasil = await Future.wait([
    ambilPelanggan(),
    ambilLayanan(),
    ambilTransaksi(),
  ]);

  stopwatch.stop();

  print('=== Bersamaan dengan Future.wait() ===');
  for (final item in hasil) {
    print(item);
  }
  print('Total waktu: ${stopwatch.elapsedMilliseconds} ms');
}

Future<void> main() async {
  await jalankanBerurutan();
  print('');
  await jalankanBersamaan();
}
