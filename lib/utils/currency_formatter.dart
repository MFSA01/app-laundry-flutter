String formatRupiah(int nominal) {
  final angka = nominal.toString();

  final hasil = angka.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );

  return 'Rp$hasil';
}
