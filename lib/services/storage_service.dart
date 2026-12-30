import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

class StorageService {
  static const _storage = FlutterSecureStorage(
    mOptions: MacOsOptions(usesDataProtectionKeychain: false),
  );
  static const _key = 'auth_token';
  static const _lock = 'biometric_lock';

  Future<String?> getToken() => _storage.read(key: _key);
  Future<void> saveToken(String token) =>
      _storage.write(key: _key, value: token);
  Future<void> deleteToken() => _storage.delete(key: _key);
  Future<bool> isLocked() async => await _storage.read(key: _lock) == '1';
  Future<void> setLocked(bool value) =>
      _storage.write(key: _lock, value: value ? '1' : null);

  Future<bool> supportsBiometrics() async {
    if (kIsWeb ||
        ![
          TargetPlatform.android,
          TargetPlatform.iOS,
          TargetPlatform.macOS,
        ].contains(defaultTargetPlatform)) {
      return false;
    }
    try {
      return (await LocalAuthentication().getAvailableBiometrics()).isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> unlock() async {
    try {
      return await LocalAuthentication().authenticate(
        localizedReason: 'Verifikasi untuk membuka sesi SmartLaundry',
        biometricOnly: true,
      );
    } catch (_) {
      return false;
    }
  }
}
