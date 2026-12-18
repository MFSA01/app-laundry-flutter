import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/pelanggan.dart';
import '../models/item_laundry.dart';

String buatRequestId() {
  final random = Random.secure();
  return List<String>.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

String formatTanggalMysql(DateTime value) {
  String dua(int angka) => angka.toString().padLeft(2, '0');

  return '${value.year.toString().padLeft(4, '0')}-'
      '${dua(value.month)}-${dua(value.day)} '
      '${dua(value.hour)}:${dua(value.minute)}:${dua(value.second)}';
}

class TransactionProvider extends ChangeNotifier {
  Pelanggan? _pelanggan;

  final List<ItemLaundry> _items = [];

  String _catatan = '';

  DateTime? _estimasiSelesai;

  String? _requestId;

  Pelanggan? get pelanggan => _pelanggan;

  List<ItemLaundry> get items => List.unmodifiable(_items);

  String get catatan => _catatan;

  DateTime? get estimasiSelesai => _estimasiSelesai;

  String get requestId => _requestId ??= buatRequestId();

  int get jumlahItem => _items.length;

  bool get isEmpty => _items.isEmpty;

  int get subtotal {
    return _items.fold<int>(0, (total, item) => total + item.subtotal);
  }

  void pilihPelanggan(Pelanggan pelanggan) {
    _pelanggan = pelanggan;
    notifyListeners();
  }

  void tambahItem(ItemLaundry item) {
    _items.add(item);
    notifyListeners();
  }

  void ubahItem(ItemLaundry itemBaru) {
    final index = _items.indexWhere((item) => item.id == itemBaru.id);

    if (index == -1) return;

    _items[index] = itemBaru;

    notifyListeners();
  }

  void hapusItem(String id) {
    _items.removeWhere((item) => item.id == id);

    notifyListeners();
  }

  void ubahCatatan(String value) {
    _catatan = value;
    notifyListeners();
  }

  void ubahEstimasi(DateTime value) {
    _estimasiSelesai = value;
    notifyListeners();
  }

  Map<String, dynamic> buatPayloadTransaksi({
    required int diskon,
    required String jenisPembayaran,
    String? metode,
    required int nominal,
  }) {
    final pelangganIni = _pelanggan;
    final estimasi = _estimasiSelesai;

    if (pelangganIni == null) {
      throw StateError('Pelanggan belum dipilih');
    }

    if (estimasi == null) {
      throw StateError('Estimasi selesai belum dipilih');
    }

    if (_items.isEmpty) {
      throw StateError('Belum ada item laundry');
    }

    final catatanTransaksi = _catatan.trim();

    return {
      'request_id': requestId,
      'pelanggan_id': pelangganIni.id,
      'estimasi_selesai': formatTanggalMysql(estimasi),
      'catatan': catatanTransaksi.isEmpty ? null : catatanTransaksi,
      'diskon': diskon,
      'items': _items.map((item) {
        final catatanItem = item.catatan?.trim();

        return {
          'layanan_id': item.layanan.id,
          'durasi': item.durasi,
          'jumlah': item.jumlah,
          'harga': item.harga,
          'catatan': (catatanItem == null || catatanItem.isEmpty)
              ? null
              : catatanItem,
        };
      }).toList(),
      'pembayaran': {
        'jenis': jenisPembayaran,
        'metode': nominal > 0 ? metode : null,
        'nominal': nominal,
      },
    };
  }

  void reset() {
    _pelanggan = null;
    _items.clear();
    _catatan = '';
    _estimasiSelesai = null;
    _requestId = null;

    notifyListeners();
  }
}
