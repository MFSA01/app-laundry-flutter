import 'package:flutter/foundation.dart';

class ApiConfig {
  static const String _baseUrlOverride = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_baseUrlOverride.isNotEmpty) {
      return _baseUrlOverride;
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }

    return 'http://localhost:8000';
  }

  static String get pelanggan => '$baseUrl/pelanggan.php';

  static String get layanan => '$baseUrl/layanan.php';

  static String get transaksi => '$baseUrl/transaksi.php';

  static String get pembayaran => '$baseUrl/pembayaran.php';
}
