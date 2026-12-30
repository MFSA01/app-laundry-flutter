import 'package:flutter/foundation.dart';

import '../models/layanan.dart';
import '../services/api_service.dart';
import '../services/laundry_service.dart';

class ServiceProvider extends ChangeNotifier {
  ServiceProvider({LaundryService? service})
    : _service = service ?? LaundryService();

  final LaundryService _service;

  List<Layanan> _layanan = [];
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

  List<Layanan> get layanan => List.unmodifiable(_layanan);

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  Future<void> loadLayanan() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = null;
    _notify();

    try {
      _layanan = await _service.getLayanan();
    } catch (e) {
      debugPrint('Laundry API Error: $e');
      _errorMessage = _pesanError(e, 'Gagal mengambil data layanan');
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  Future<Layanan> tambahLayanan(Layanan layanan) async {
    final hasil = await _service.tambahLayanan(layanan);
    _layanan.add(hasil);
    _notify();
    return hasil;
  }

  Future<Layanan> ubahLayanan(Layanan layanan) async {
    final hasil = await _service.ubahLayanan(layanan);
    final index = _layanan.indexWhere((item) => item.id == hasil.id);

    if (index >= 0) {
      _layanan[index] = hasil;
    }

    _notify();
    return hasil;
  }

  Future<void> hapusLayanan(String id) async {
    await _service.hapusLayanan(id);
    _layanan.removeWhere((item) => item.id == id);
    _notify();
  }

  List<Layanan> cariLayanan(String keyword) {
    final pencarian = keyword.trim().toLowerCase();

    if (pencarian.isEmpty) {
      return List<Layanan>.from(_layanan);
    }

    return _layanan.where((item) {
      return item.nama.toLowerCase().contains(pencarian) ||
          item.satuan.toLowerCase().contains(pencarian);
    }).toList();
  }

  String _pesanError(Object error, String fallback) {
    if (error is ApiException) {
      return error.message;
    }

    return fallback;
  }
}
