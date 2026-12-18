import '../config/api_config.dart';
import '../models/layanan.dart';
import 'api_service.dart';

class LaundryService {
  LaundryService({ApiService? apiService})
    : _apiService = apiService ?? ApiService();

  final ApiService _apiService;

  Future<List<Layanan>> getLayanan() async {
    final data = await _apiService.getList(ApiConfig.layanan);

    return data.map((item) {
      return Layanan.fromJson(Map<String, dynamic>.from(item as Map));
    }).toList();
  }

  Future<Layanan> tambahLayanan(Layanan layanan) async {
    final data = await _apiService.post(ApiConfig.layanan, layanan.toJson());
    final id = (data as Map)['id'].toString();

    return Layanan(
      id: id,
      nama: layanan.nama,
      satuan: layanan.satuan,
      hargaReguler: layanan.hargaReguler,
      hargaExpress: layanan.hargaExpress,
    );
  }

  Future<Layanan> ubahLayanan(Layanan layanan) async {
    final data = await _apiService.put(
      ApiConfig.layanan,
      layanan.toJson(),
      queryParameters: {'id': layanan.id},
    );
    final id = (data as Map)['id']?.toString() ?? layanan.id;

    return Layanan(
      id: id,
      nama: layanan.nama,
      satuan: layanan.satuan,
      hargaReguler: layanan.hargaReguler,
      hargaExpress: layanan.hargaExpress,
    );
  }

  Future<void> hapusLayanan(String id) async {
    await _apiService.delete(ApiConfig.layanan, queryParameters: {'id': id});
  }
}
