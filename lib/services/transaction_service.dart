import '../config/api_config.dart';
import '../models/transaksi.dart';
import 'api_service.dart';

class TransactionService {
  TransactionService({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  Future<Transaksi> simpanTransaksi(Map<String, dynamic> data) async {
    final hasil = await _apiService.post(ApiConfig.transaksi, data);
    return Transaksi.fromJson(Map<String, dynamic>.from(hasil as Map));
  }

  Future<List<Transaksi>> getTransaksi() async {
    final data = await _apiService.getList(ApiConfig.transaksi);

    return data.map((item) {
      return Transaksi.fromJson(Map<String, dynamic>.from(item as Map));
    }).toList();
  }

  Future<Map<String, dynamic>> getDetail(String id) async {
    final data = await _apiService.request(
      'GET',
      ApiConfig.transaksi,
      queryParameters: {'id': id},
    );

    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> updateStatus(String id, String status) async {
    await _apiService.put(
      ApiConfig.transaksi,
      {'status_laundry': status},
      queryParameters: {'id': id},
    );
  }

  Future<void> tambahPembayaran({
    required String transaksiId,
    required String metode,
    required int nominal,
  }) async {
    await _apiService.post(ApiConfig.pembayaran, {
      'transaksi_id': transaksiId,
      'metode': metode,
      'nominal': nominal,
    });
  }
}
