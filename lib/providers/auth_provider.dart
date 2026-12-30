import 'dart:async';

import 'package:flutter/foundation.dart';

import '../config/api_config.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthService? service, StorageService? storage})
    : _service = service ?? AuthService(),
      _storage = storage ?? StorageService();

  final AuthService _service;
  final StorageService _storage;
  Timer? _expiry;
  User? _user;
  ApiService? _api;
  bool _loading = false;
  bool _clearing = false;
  bool _initialized = false;
  bool _retry = false;
  bool _locked = false;
  bool _disposed = false;
  String? _error;

  User? get user => _user;
  ApiService? get api => _api;
  String? get token => _api?.token;
  bool get isAuthenticated => _user != null && _api != null;
  bool get isOwner => _user?.isOwner ?? false;
  bool get isStaff => _user?.isStaff ?? false;
  bool get isInitialized => _initialized;
  bool get isLoading => _loading || _clearing;
  bool get canRetry => _retry;
  bool get biometricLock => _locked;
  String? get errorMessage => _error;
  Future<bool> supportsBiometrics() => _storage.supportsBiometrics();

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    if (isLoading || _disposed) return false;
    _loading = true;
    _error = null;
    _changed();
    try {
      await action();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Tidak dapat memproses sesi. Periksa koneksi dan penyimpanan perangkat.';
    } finally {
      _loading = false;
      _initialized = true;
      _changed();
    }
    return false;
  }

  void _start(Session session) {
    if (_disposed) return;
    _retry = false;
    _user = session.user;
    final token = session.token;
    _expiry = Timer(Duration(seconds: session.expiresIn), expireSession);
    // Respons 401 yang terlambat tidak boleh menutup sesi lain.
    _api = _service.session(
      token,
      onUnauthorized: () async {
        if (_api?.token == token) await expireSession();
      },
    );
  }

  Future<bool> initialize() => _run(() async {
    if (isAuthenticated) return;
    _retry = true;
    final saved = await _storage.getToken();
    if (saved == null) {
      _retry = false;
      return;
    }
    _locked = await _storage.isLocked();
    if (_locked && !await _storage.unlock()) {
      throw const ApiException(
        'Verifikasi biometrik dibatalkan. Coba lagi atau masuk dengan kata sandi.',
      );
    }
    try {
      _start(await _service.getProfile(saved));
    } on ApiException catch (e) {
      if (e.statusCode == 401) await expireSession();
      rethrow;
    }
  });

  Future<bool> login(String email, String password) => _run(() async {
    final result = await _service.login(email, password);
    try {
      await _storage.saveToken(result.token);
      await _storage.setLocked(false);
    } catch (_) {
      final session = _service.session(result.token);
      try {
        await _service.logout(session);
      } finally {
        session.close();
      }
      rethrow;
    }
    _locked = false;
    _start(result);
  });

  Future<void> _clear(String? message) async {
    if (_clearing) return;
    _clearing = true;
    _expiry?.cancel();
    _api?.close();
    _api = null;
    _user = null;
    _retry = false;
    _error = message;
    _changed();
    try {
      await _storage.deleteToken();
    } catch (_) {
      _error = 'Sesi ditutup. Token lokal gagal dihapus.';
    } finally {
      _clearing = false;
      _changed();
    }
  }

  Future<void> expireSession() =>
      _clear('Sesi telah berakhir. Silakan masuk kembali.');

  Future<bool> logout({bool all = false}) => _run(() async {
    await _service.logout(_api!, all: all);
    await _clear(null);
  });

  Future<bool> updateProfile(String nama, String telepon, String cabang) =>
      _run(() async {
        final api = _api!;
        final data = await api.put(ApiConfig.auth('me'), {
          'nama': nama,
          'telepon': telepon,
          'cabang': cabang,
        });
        if (_api == api) _user = User.fromJson(data);
      });

  Future<bool> changePassword(String current, String next) => _run(() async {
    await _api!.post(ApiConfig.auth('password'), {
      'current_password': current,
      'new_password': next,
    });
    await _clear('Kata sandi diubah. Silakan masuk kembali.');
  });

  Future<bool> setBiometricLock(bool value) => _run(() async {
    if (!await _storage.unlock()) {
      throw const ApiException('Verifikasi biometrik gagal atau dibatalkan.');
    }
    await _storage.setLocked(value);
    _locked = value;
  });

  @override
  void dispose() {
    _disposed = true;
    _expiry?.cancel();
    _api?.close();
    super.dispose();
  }
}
