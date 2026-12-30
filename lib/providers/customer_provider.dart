import 'package:flutter/foundation.dart';

import '../models/pelanggan.dart';
import '../services/api_service.dart';
import '../services/customer_service.dart';

class CustomerProvider extends ChangeNotifier {
  CustomerProvider({CustomerService? service})
    : _service = service ?? CustomerService();

  final CustomerService _service;

  List<Pelanggan> _pelanggan = [];
  bool _isLoading = false;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  // Respons yang selesai setelah logout tidak lagi memiliki pendengar.
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  String? _errorMessage;

  List<Pelanggan> get pelanggan => List.unmodifiable(_pelanggan);

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  Future<void> loadPelanggan() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      _pelanggan = await _service.getPelanggan();
    } catch (e) {
      debugPrint('Customer API Error: $e');
      _errorMessage = _pesanError(e, 'Gagal mengambil data pelanggan');
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<Pelanggan> tambahPelanggan(Pelanggan pelanggan) async {
    final hasil = await _service.tambahPelanggan(pelanggan);
    _pelanggan.add(hasil);
    _notify();
    return hasil;
  }

  Future<Pelanggan> ubahPelanggan(Pelanggan pelanggan) async {
    final hasil = await _service.ubahPelanggan(pelanggan);
    final index = _pelanggan.indexWhere((item) => item.id == hasil.id);

    if (index >= 0) {
      _pelanggan[index] = hasil;
    }

    _notify();
    return hasil;
  }

  Future<void> hapusPelanggan(String id) async {
    await _service.hapusPelanggan(id);
    _pelanggan.removeWhere((item) => item.id == id);
    _notify();
  }

  List<Pelanggan> cariPelanggan(String keyword) {
    final pencarian = keyword.trim().toLowerCase();

    if (pencarian.isEmpty) {
      return List<Pelanggan>.from(_pelanggan);
    }

    return _pelanggan.where((item) {
      return item.nama.toLowerCase().contains(pencarian) ||
          item.nomorWhatsApp.toLowerCase().contains(pencarian) ||
          (item.alamat ?? '').toLowerCase().contains(pencarian);
    }).toList();
  }

  String _pesanError(Object error, String fallback) {
    if (error is ApiException) {
      return error.message;
    }

    return fallback;
  }
}
