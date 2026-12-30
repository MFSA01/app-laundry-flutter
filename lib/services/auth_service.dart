import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/user.dart';
import 'api_service.dart';

typedef Session = ({User user, String token, int expiresIn});

class AuthService {
  AuthService({http.Client Function()? createClient})
    : _createClient = createClient ?? http.Client.new;

  final http.Client Function() _createClient;

  ApiService session(String token, {Future<void> Function()? onUnauthorized}) =>
      ApiService(
        client: _createClient(),
        token: token,
        onUnauthorized: onUnauthorized,
      );

  Future<Session> login(String email, String password) async {
    final api = ApiService(client: _createClient());
    try {
      final data = await api.post(ApiConfig.auth('login'), {
        'email': email.trim(),
        'password': password,
      });
      final token = data['token'] as String;
      if (token.isEmpty) throw const FormatException('Token kosong');
      return (
        user: User.fromJson(data['user']),
        token: token,
        expiresIn: data['expires_in'] as int,
      );
    } finally {
      api.close();
    }
  }

  Future<Session> getProfile(String token) async {
    final api = session(token);
    try {
      final data = await api.request('GET', ApiConfig.auth('me'));
      return (
        user: User.fromJson(data),
        token: token,
        expiresIn: data['expires_in'] as int,
      );
    } finally {
      api.close();
    }
  }

  Future<void> logout(ApiService api, {bool all = false}) async {
    await api.post(ApiConfig.auth('logout'), {'all': all});
  }
}
