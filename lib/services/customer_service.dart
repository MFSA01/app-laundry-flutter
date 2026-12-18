import '../config/api_config.dart';
import '../models/pelanggan.dart';
import 'api_service.dart';

class CustomerService {
  CustomerService({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  Future<List<Pelanggan>> getPelanggan() async {
    final data = await _apiService.getList(ApiConfig.pelanggan);

    return data.map((item) {
      return Pelanggan.fromJson(Map<String, dynamic>.from(item as Map));
    }).toList();
  }

  Future<Pelanggan> tambahPelanggan(Pelanggan pelanggan) async {
    final data = await _apiService.post(
      ApiConfig.pelanggan,
      pelanggan.toJson(),
    );
    return Pelanggan.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<Pelanggan> ubahPelanggan(Pelanggan pelanggan) async {
    final data = await _apiService.put(
      ApiConfig.pelanggan,
      pelanggan.toJson(),
      queryParameters: {'id': pelanggan.id},
    );
    return Pelanggan.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<void> hapusPelanggan(String id) async {
    await _apiService.delete(ApiConfig.pelanggan, queryParameters: {'id': id});
  }
}
