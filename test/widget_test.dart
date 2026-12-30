import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:smart_laundry/main.dart';
import 'package:smart_laundry/providers/auth_provider.dart';
import 'package:smart_laundry/providers/transaction_provider.dart';
import 'package:smart_laundry/screens/dashboard_screen.dart';
import 'package:smart_laundry/screens/login_screen_class.dart';
import 'package:smart_laundry/services/api_service.dart';
import 'package:smart_laundry/services/auth_service.dart';
import 'package:smart_laundry/services/storage_service.dart';

class _Storage extends StorageService {
  String? saved;
  bool locked = false;
  bool allowed = false;
  @override
  Future<String?> getToken() async => saved;
  @override
  Future<void> saveToken(String token) async => saved = token;
  @override
  Future<void> deleteToken() async => saved = null;
  @override
  Future<bool> supportsBiometrics() async => true;
  @override
  Future<bool> isLocked() async => locked;
  @override
  Future<void> setLocked(bool value) async => locked = value;
  @override
  Future<bool> unlock() async => allowed;
}

const _staff = {
  'id': 2,
  'nama': 'Siti Amelia',
  'email': 'staff@laundry.com',
  'role': 'staff',
};
const _owner = {
  'id': 1,
  'nama': 'Owner Laundry',
  'email': 'owner@laundry.com',
  'role': 'owner',
};

http.Response _response(dynamic data, [int code = 200]) => http.Response(
  jsonEncode({
    'success': code == 200,
    'data': data,
    'message': 'Email atau kata sandi salah.',
  }),
  code,
);

class _Server {
  final storage = _Storage();
  int status = 200;
  int requests = 0;
  bool loggedOut = false;
  Completer<void>? wait;
  late final auth = AuthProvider(
    storage: storage,
    service: AuthService(createClient: () => MockClient(handle)),
  );

  Future<http.Response> handle(http.Request request) async {
    requests++;
    if (request.url.path == '/auth/login.php') {
      expect(request.headers['Authorization'], isNull);
      final data = jsonDecode(request.body);
      await wait?.future;
      if (data['password'] != 'RahasiaA! ') return _response(null, 401);
      final owner = data['email'] == 'pemilik@example.org';
      return _response({
        'expires_in': 86400,
        'user': owner ? _owner : _staff,
        'token': owner ? 'o' : 's',
      });
    }
    final header = request.headers['Authorization'];
    expect(header, anyOf('Bearer o', 'Bearer s'));
    if (status == 401) return http.Response('Unauthorized', 401);
    if (status == 0) throw http.ClientException('offline');
    if (status != 200) return _response(null, status);
    switch (request.url.path) {
      case '/auth/me.php':
        return _response({
          ...header == 'Bearer o' ? _owner : _staff,
          'expires_in': 600,
        });
      case '/auth/logout.php':
        expect(request.method, 'POST');
        loggedOut = true;
        return _response(null);
      case '/laporan/keuangan.php':
        expect(header, 'Bearer o');
        return _response({
          'tagihan': 8000,
          'transaksi': 1,
          'pemasukan': 5000,
          'piutang': 3000,
        });
      default:
        return _response([]);
    }
  }
}

Future<void> _pumpApp(WidgetTester tester, _Server server) async {
  await tester.binding.setSurfaceSize(const Size(420, 1050));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(SmartLaundryApp(createAuth: () => server.auth));
  await tester.pumpAndSettle();
}

Future<void> _login(
  WidgetTester tester, {
  bool owner = false,
  String password = 'RahasiaA! ',
}) async {
  await tester.enterText(
    find.byType(TextFormField).first,
    owner ? 'pemilik@example.org' : 'staff@laundry.com',
  );
  await tester.enterText(find.byType(TextFormField).last, password);
  await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Durasi tersisa menutup aplikasi yang dibiarkan terbuka', (
    tester,
  ) async {
    final server = _Server();
    server.storage.saved = 's';
    await _pumpApp(tester, server);
    expect(server.auth.isAuthenticated, isTrue);
    await tester.pump(const Duration(minutes: 10));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(server.storage.saved, isNull);
  });

  testWidgets(
    'Gagal logout saat offline mempertahankan sesi untuk dicoba lagi',
    (tester) async {
      final server = _Server();
      await _pumpApp(tester, server);
      await _login(tester);
      server.status = 0;
      await _tap(tester, 'Profil');
      await _tap(tester, 'Keluar dari Akun');
      await _tap(tester, 'Keluar');
      expect(server.auth.isStaff, isTrue);
      expect(server.storage.saved, 's');
      expect(find.text('Periksa koneksi internet'), findsOneWidget);
    },
  );

  testWidgets('Tanpa token langsung ke login dan input kosong ditolak', (
    tester,
  ) async {
    final server = _Server();
    await _pumpApp(tester, server);
    expect(find.byType(LoginScreen), findsOneWidget);
    await _tap(tester, 'Masuk');
    expect(find.text('Masukkan email.'), findsOneWidget);
    expect(server.requests, 0);
  });

  testWidgets('Login ditolak API dan kata sandi peka huruf serta spasi', (
    tester,
  ) async {
    final server = _Server();
    await _pumpApp(tester, server);
    await _login(tester, password: 'rahasiaa!');
    expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);
    expect(server.storage.saved, isNull);
  });

  testWidgets('Login menampilkan loading dan menolak submit ganda', (
    tester,
  ) async {
    final server = _Server()..wait = Completer<void>();
    await _pumpApp(tester, server);
    await tester.enterText(
      find.byType(TextFormField).first,
      'staff@laundry.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'RahasiaA! ');
    await tester.tap(find.text('Masuk'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(await server.auth.login('user@example.com', 'password'), isFalse);
    server.wait!.complete();
    await tester.pumpAndSettle();
    expect(server.requests, 1);
    expect(server.storage.saved, 's');
  });

  testWidgets(
    'Owner dari API mendapat laporan, pengguna, master layanan dan profil',
    (tester) async {
      final server = _Server();
      await _pumpApp(tester, server);
      await _login(tester, owner: true);
      expect(find.text('Halo, Owner Laundry'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);
      await _tap(tester, 'Master');
      expect(find.text('Master Layanan'), findsOneWidget);
      expect(find.text('Manajemen Pengguna'), findsOneWidget);
      await _tap(tester, 'Keuangan');
      expect(find.text('Laporan Keuangan'), findsOneWidget);
      expect(find.text('Rp5.000'), findsOneWidget);
    },
  );

  testWidgets('Staff hanya mendapat menu operasional dan profil dari server', (
    tester,
  ) async {
    await _pumpApp(tester, _Server());
    await _login(tester);
    expect(find.text('Halo, Siti Amelia'), findsOneWidget);
    expect(find.text('Keuangan'), findsNothing);
    await _tap(tester, 'Master');
    expect(find.text('Manajemen Pelanggan'), findsOneWidget);
    expect(find.text('Manajemen Pengguna'), findsNothing);
    expect(find.text('Master Layanan'), findsNothing);
    await _tap(tester, 'Profil');
    expect(find.text('Siti Amelia'), findsNWidgets(2));
    expect(find.text('staff@laundry.com'), findsOneWidget);
  });

  testWidgets('Auto login memvalidasi token, logout menghapus sesi dan draft', (
    tester,
  ) async {
    final server = _Server();
    server.storage.saved = 'o';
    await _pumpApp(tester, server);
    expect(server.requests, 1);
    expect(server.auth.isOwner, isTrue);
    TransactionProvider draft() => tester
        .element(find.byType(DashboardScreen))
        .read<TransactionProvider>();
    final first = draft();
    await _tap(tester, 'Profil');
    await _tap(tester, 'Keluar dari Akun');
    expect(find.text('Keluar dari akun?'), findsOneWidget);
    await _tap(tester, 'Batal');
    expect(server.loggedOut, isFalse);
    await _tap(tester, 'Keluar dari Akun');
    await _tap(tester, 'Keluar');
    expect(server.loggedOut, isTrue);
    expect(server.storage.saved, isNull);
    expect(find.byType(LoginScreen), findsOneWidget);
    await _login(tester);
    expect(draft(), isNot(same(first)));
    expect(server.auth.isStaff, isTrue);
  });

  testWidgets('Sesi kedaluwarsa saat membuka aplikasi', (tester) async {
    final server = _Server()..status = 401;
    server.storage.saved = 's';
    await _pumpApp(tester, server);
    expect(server.storage.saved, isNull);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.textContaining('Sesi telah berakhir'), findsOneWidget);
  });

  testWidgets('Koneksi gagal tidak menghapus token dan validasi bisa diulang', (
    tester,
  ) async {
    final server = _Server()..status = 0;
    server.storage.saved = 's';
    await _pumpApp(tester, server);
    expect(server.storage.saved, 's');
    expect(server.auth.isAuthenticated, isFalse);
    server.status = 200;
    await _tap(tester, 'Coba validasi sesi kembali');
    expect(server.auth.isStaff, isTrue);
  });

  testWidgets('401 di halaman bertumpuk menutup seluruh navigator', (
    tester,
  ) async {
    final server = _Server();
    await _pumpApp(tester, server);
    await _login(tester, owner: true);
    await _tap(tester, 'Master');
    server.status = 401;
    await _tap(tester, 'Manajemen Pengguna');
    expect(find.byType(DashboardScreen, skipOffstage: false), findsNothing);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(server.storage.saved, isNull);
  });

  test('403 tidak menutup sesi', () async {
    final server = _Server();
    server.storage.saved = 's';
    await server.auth.initialize();
    server.status = 403;
    await expectLater(
      server.auth.api!.getList('http://localhost/users.php'),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 403)),
    );
    expect(server.auth.isStaff, isTrue);
    expect(server.storage.saved, 's');
    server.auth.dispose();
  });

  test('Biometrik harus berhasil sebelum token tersimpan dikirim', () async {
    final server = _Server();
    server.storage
      ..saved = 's'
      ..locked = true;
    await server.auth.initialize();
    expect(server.requests, 0);
    expect(server.auth.isAuthenticated, isFalse);
    server.storage.allowed = true;
    await server.auth.initialize();
    expect(server.auth.isStaff, isTrue);
    server.auth.dispose();
  });
}
