import 'package:smart_laundry/models/layanan.dart';
import 'package:smart_laundry/models/pelanggan.dart';
import 'package:smart_laundry/models/transaksi.dart';
import 'package:smart_laundry/services/customer_service.dart';
import 'package:smart_laundry/services/laundry_service.dart';
import 'package:smart_laundry/services/transaction_service.dart';

class FakeCustomerService implements CustomerService {
  FakeCustomerService(List<Pelanggan> data, {this.error, this.saveError})
    : data = List.of(data);

  final List<Pelanggan> data;
  Object? error;
  Object? saveError;

  int _nextId = 1;
  int tambahCount = 0;
  int ubahCount = 0;
  int hapusCount = 0;
  String? terakhirDihapus;

  @override
  Future<List<Pelanggan>> getPelanggan() async {
    if (error != null) {
      throw error!;
    }

    return List<Pelanggan>.from(data);
  }

  @override
  Future<Pelanggan> tambahPelanggan(Pelanggan pelanggan) async {
    if (saveError != null) {
      throw saveError!;
    }

    tambahCount++;
    final hasil = Pelanggan(
      id: pelanggan.id.isEmpty ? 'NEW-${_nextId++}' : pelanggan.id,
      nama: pelanggan.nama,
      nomorWhatsApp: pelanggan.nomorWhatsApp,
      alamat: pelanggan.alamat,
    );
    data.add(hasil);
    return hasil;
  }

  @override
  Future<Pelanggan> ubahPelanggan(Pelanggan pelanggan) async {
    if (saveError != null) {
      throw saveError!;
    }

    ubahCount++;
    final hasil = Pelanggan(
      id: pelanggan.id,
      nama: pelanggan.nama,
      nomorWhatsApp: pelanggan.nomorWhatsApp,
      alamat: pelanggan.alamat,
    );
    final index = data.indexWhere((item) => item.id == hasil.id);
    if (index >= 0) {
      data[index] = hasil;
    }
    return hasil;
  }

  @override
  Future<void> hapusPelanggan(String id) async {
    if (saveError != null) {
      throw saveError!;
    }

    hapusCount++;
    terakhirDihapus = id;
    data.removeWhere((item) => item.id == id);
  }
}

class FakeLaundryService implements LaundryService {
  FakeLaundryService(List<Layanan> data, {this.error, this.saveError})
    : data = List.of(data);

  final List<Layanan> data;
  Object? error;
  Object? saveError;

  int _nextId = 1;
  int tambahCount = 0;
  int ubahCount = 0;
  int hapusCount = 0;
  String? terakhirDihapus;

  @override
  Future<List<Layanan>> getLayanan() async {
    if (error != null) {
      throw error!;
    }

    return List<Layanan>.from(data);
  }

  @override
  Future<Layanan> tambahLayanan(Layanan layanan) async {
    if (saveError != null) {
      throw saveError!;
    }

    tambahCount++;
    final hasil = Layanan(
      id: layanan.id.isEmpty ? 'NEW-L-${_nextId++}' : layanan.id,
      nama: layanan.nama,
      satuan: layanan.satuan,
      hargaReguler: layanan.hargaReguler,
      hargaExpress: layanan.hargaExpress,
    );
    data.add(hasil);
    return hasil;
  }

  @override
  Future<Layanan> ubahLayanan(Layanan layanan) async {
    if (saveError != null) {
      throw saveError!;
    }

    ubahCount++;
    final hasil = Layanan(
      id: layanan.id,
      nama: layanan.nama,
      satuan: layanan.satuan,
      hargaReguler: layanan.hargaReguler,
      hargaExpress: layanan.hargaExpress,
    );
    final index = data.indexWhere((item) => item.id == hasil.id);
    if (index >= 0) {
      data[index] = hasil;
    }
    return hasil;
  }

  @override
  Future<void> hapusLayanan(String id) async {
    if (saveError != null) {
      throw saveError!;
    }

    hapusCount++;
    terakhirDihapus = id;
    data.removeWhere((item) => item.id == id);
  }
}

class FakeTransactionService implements TransactionService {
  @override
  Future<void> updateStatus(String id, String status) async {
    throw UnimplementedError();
  }

  FakeTransactionService(
    List<Transaksi> data, {
    this.error,
    this.simpanError,
    this.hasilSimpan,
    this.pembayaranError,
    this.onTambahPembayaran,
  }) : data = List.of(data);

  final List<Transaksi> data;
  Object? error;
  Object? simpanError;
  Transaksi? hasilSimpan;
  Object? pembayaranError;
  void Function(String transaksiId, String metode, int nominal)?
  onTambahPembayaran;

  Map<String, dynamic>? payloadTerakhir;
  String? transaksiIdTerakhir;
  String? metodeTerakhir;
  int? nominalTerakhir;
  int getTransaksiCount = 0;

  @override
  Future<List<Transaksi>> getTransaksi() async {
    getTransaksiCount++;
    if (error != null) {
      throw error!;
    }

    return List<Transaksi>.from(data);
  }

  @override
  Future<Transaksi> simpanTransaksi(Map<String, dynamic> data) async {
    payloadTerakhir = Map<String, dynamic>.from(data);

    if (simpanError != null) {
      throw simpanError!;
    }

    final hasil = hasilSimpan;
    if (hasil == null) {
      throw StateError('hasilSimpan belum diatur pada FakeTransactionService');
    }

    this.data.insert(0, hasil);
    return hasil;
  }

  @override
  Future<Map<String, dynamic>> getDetail(String id) async {
    if (error != null) {
      throw error!;
    }

    final transaksi = data.firstWhere(
      (item) => item.id == id,
      orElse: () => throw StateError('Transaksi tidak ditemukan'),
    );
    return transaksi.toJson();
  }

  @override
  Future<void> tambahPembayaran({
    required String transaksiId,
    required String metode,
    required int nominal,
  }) async {
    transaksiIdTerakhir = transaksiId;
    metodeTerakhir = metode;
    nominalTerakhir = nominal;

    if (pembayaranError != null) {
      throw pembayaranError!;
    }

    onTambahPembayaran?.call(transaksiId, metode, nominal);
  }
}
