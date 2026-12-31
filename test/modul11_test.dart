import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:smart_laundry/models/layanan.dart';
import 'package:smart_laundry/models/pelanggan.dart';
import 'package:smart_laundry/models/transaksi.dart';
import 'package:smart_laundry/providers/customer_provider.dart';
import 'package:smart_laundry/providers/service_provider.dart';
import 'package:smart_laundry/screens/customer_api_demo_screen.dart';
import 'package:smart_laundry/screens/customer_screen.dart';
import 'package:smart_laundry/screens/transaction_list_screen.dart';
import 'package:smart_laundry/services/api_service.dart';
import 'package:smart_laundry/services/customer_service.dart';
import 'package:smart_laundry/services/transaction_service.dart';
import 'package:smart_laundry/widgets/api_error_widget.dart';

import 'support/fake_services.dart';

const _nadia = Pelanggan(
  id: 'P001',
  nama: 'Nadia Putri',
  nomorWhatsApp: '081200001234',
  alamat: 'Jl. Melati No. 10',
);

const _budi = Pelanggan(
  id: 'P002',
  nama: 'Budi Santoso',
  nomorWhatsApp: '081322224567',
);

const _umum = Pelanggan(id: 'UMUM', nama: 'Pelanggan Umum', nomorWhatsApp: '');

const _layanan = [
  Layanan(
    id: 'L001',
    nama: 'Cuci Setrika',
    satuan: 'kg',
    hargaReguler: 8000,
    hargaExpress: 12000,
  ),
  Layanan(
    id: 'L004',
    nama: 'Bedcover',
    satuan: 'pcs',
    hargaReguler: 25000,
    hargaExpress: 35000,
  ),
];

const _transaksi = [
  Transaksi(
    id: '1',
    invoice: 'INV-001',
    namaPelanggan: 'Nadia Putri',
    subtotal: 43000,
    diskon: 0,
    total: 43000,
    dibayar: 43000,
    sisa: 0,
    statusLaundry: 'Dicuci',
    statusPembayaran: 'Lunas',
  ),
  Transaksi(
    id: '2',
    invoice: 'INV-002',
    namaPelanggan: 'Budi Santoso',
    subtotal: 25000,
    diskon: 0,
    total: 25000,
    dibayar: 10000,
    sisa: 15000,
    statusLaundry: 'Siap Diambil',
    statusPembayaran: 'DP',
  ),
];

Future<void> _pump(WidgetTester tester, Widget widget) async {
  await tester.binding.setSurfaceSize(const Size(420, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(widget);
  await tester.pumpAndSettle();
}

class _PendingCustomerService implements CustomerService {
  _PendingCustomerService(this.future);

  final Future<List<Pelanggan>> future;

  @override
  Future<List<Pelanggan>> getPelanggan() => future;

  @override
  Future<Pelanggan> tambahPelanggan(Pelanggan pelanggan) {
    throw UnimplementedError();
  }

  @override
  Future<Pelanggan> ubahPelanggan(Pelanggan pelanggan) {
    throw UnimplementedError();
  }

  @override
  Future<void> hapusPelanggan(String id) {
    throw UnimplementedError();
  }
}

class _FlakyCustomerService implements CustomerService {
  _FlakyCustomerService(this.data);

  final List<Pelanggan> data;
  int panggilan = 0;

  @override
  Future<List<Pelanggan>> getPelanggan() async {
    panggilan++;

    if (panggilan == 1) {
      throw const ApiException('Periksa koneksi internet');
    }

    return List<Pelanggan>.from(data);
  }

  @override
  Future<Pelanggan> tambahPelanggan(Pelanggan pelanggan) {
    throw UnimplementedError();
  }

  @override
  Future<Pelanggan> ubahPelanggan(Pelanggan pelanggan) {
    throw UnimplementedError();
  }

  @override
  Future<void> hapusPelanggan(String id) {
    throw UnimplementedError();
  }
}

class _FlakyTransactionService implements TransactionService {
  @override
  Future<void> updateStatus(String id, String status) async {
    throw UnimplementedError();
  }

  _FlakyTransactionService(this.data);

  final List<Transaksi> data;
  int panggilan = 0;

  @override
  Future<List<Transaksi>> getTransaksi() async {
    panggilan++;

    if (panggilan == 1) {
      throw const ApiException('Server sedang mengalami gangguan');
    }

    return List<Transaksi>.from(data);
  }

  @override
  Future<Transaksi> simpanTransaksi(Map<String, dynamic> data) {
    throw UnimplementedError();
  }

  @override
  Future<Map<String, dynamic>> getDetail(String id) {
    throw UnimplementedError();
  }

  @override
  Future<void> tambahPembayaran({
    required String transaksiId,
    required String metode,
    required int nominal,
  }) {
    throw UnimplementedError();
  }
}

http.Response _jsonResponse(Map<String, dynamic> body, {int statusCode = 200}) {
  return http.Response(
    jsonEncode(body),
    statusCode,
    headers: const {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  group('Model JSON', () {
    test('Pelanggan.fromJson dan toJson', () {
      final pelanggan = Pelanggan.fromJson(const {
        'id': 'P002',
        'nama': 'Budi Santoso',
        'nomor_whatsapp': null,
        'alamat': null,
      });

      expect(pelanggan.id, 'P002');
      expect(pelanggan.nama, 'Budi Santoso');
      expect(pelanggan.nomorWhatsApp, '');
      expect(pelanggan.kontak, 'Tanpa nomor WhatsApp');
      expect(pelanggan.alamat, isNull);
      expect(pelanggan.toJson(), {
        'id': 'P002',
        'nama': 'Budi Santoso',
        'nomor_whatsapp': '',
        'alamat': null,
      });
    });

    test('Layanan.fromJson mengonversi harga dan toJson mengembalikan map', () {
      final layanan = Layanan.fromJson(const {
        'id': 'L001',
        'nama': 'Cuci Setrika',
        'satuan': 'kg',
        'harga_reguler': '8000',
        'harga_express': 12000,
      });

      expect(layanan.id, 'L001');
      expect(layanan.hargaReguler, 8000);
      expect(layanan.hargaExpress, 12000);
      expect(layanan.getHarga('Express'), 12000);
      expect(layanan.toJson(), {
        'id': 'L001',
        'nama': 'Cuci Setrika',
        'satuan': 'kg',
        'harga_reguler': 8000,
        'harga_express': 12000,
      });
    });

    test('Transaksi.fromJson dan toJson', () {
      final transaksi = Transaksi.fromJson(const {
        'id': 1,
        'invoice': 'INV-000001',
        'nama_pelanggan': 'Nadia Putri',
        'subtotal': '43000',
        'diskon': 3000,
        'total': 40000,
        'dibayar': 20000,
        'sisa': 20000,
        'status_laundry': 'Dicuci',
        'status_pembayaran': 'DP',
      });

      expect(transaksi.id, '1');
      expect(transaksi.invoice, 'INV-000001');
      expect(transaksi.namaPelanggan, 'Nadia Putri');
      expect(transaksi.subtotal, 43000);
      expect(transaksi.diskon, 3000);
      expect(transaksi.total, 40000);
      expect(transaksi.dibayar, 20000);
      expect(transaksi.sisa, 20000);
      expect(transaksi.statusLaundry, 'Dicuci');
      expect(transaksi.statusPembayaran, 'DP');
      expect(transaksi.toJson(), {
        'id': '1',
        'invoice': 'INV-000001',
        'nama_pelanggan': 'Nadia Putri',
        'subtotal': 43000,
        'diskon': 3000,
        'total': 40000,
        'dibayar': 20000,
        'sisa': 20000,
        'status_laundry': 'Dicuci',
        'status_pembayaran': 'DP',
      });
    });
  });

  group('ApiService', () {
    test('mengambil dan men-decode data List dari response sukses', () async {
      final apiService = ApiService(
        client: MockClient((request) async {
          expect(request.method, 'GET');
          expect(request.url.toString(), 'http://localhost:8000/layanan.php');
          expect(request.headers['Accept'], 'application/json');

          return _jsonResponse({
            'success': true,
            'message': 'Data layanan berhasil diperoleh',
            'data': [
              {
                'id': 'L001',
                'nama': 'Cuci Setrika',
                'satuan': 'kg',
                'harga_reguler': 8000,
                'harga_express': 12000,
              },
            ],
          });
        }),
      );

      final data = await apiService.getList(
        'http://localhost:8000/layanan.php',
      );

      expect(data, hasLength(1));
      expect((data.first as Map)['nama'], 'Cuci Setrika');
    });

    test(
      'menangani status 404, 500, success false, dan format salah',
      () async {
        final notFound = ApiService(
          client: MockClient((_) async => _jsonResponse({}, statusCode: 404)),
        );

        await expectLater(
          notFound.getList('http://localhost/pelanggan.php'),
          throwsA(
            isA<ApiException>().having(
              (error) => error.message,
              'message',
              'Layanan tidak ditemukan',
            ),
          ),
        );

        final serverError = ApiService(
          client: MockClient((_) async => _jsonResponse({}, statusCode: 500)),
        );

        await expectLater(
          serverError.getList('http://localhost/pelanggan.php'),
          throwsA(
            isA<ApiException>().having(
              (error) => error.message,
              'message',
              'Server sedang mengalami gangguan',
            ),
          ),
        );

        final failed = ApiService(
          client: MockClient(
            (_) async => _jsonResponse({
              'success': false,
              'message': 'Data belum tersedia',
            }),
          ),
        );

        await expectLater(
          failed.getList('http://localhost/pelanggan.php'),
          throwsA(
            isA<ApiException>().having(
              (error) => error.message,
              'message',
              'Data belum tersedia',
            ),
          ),
        );

        final invalid = ApiService(
          client: MockClient((_) async => http.Response('bukan-json', 200)),
        );

        await expectLater(
          invalid.getList('http://localhost/pelanggan.php'),
          throwsA(
            isA<ApiException>().having(
              (error) => error.message,
              'message',
              'Data server tidak sesuai format',
            ),
          ),
        );
      },
    );

    test('menolak data yang bukan List', () async {
      final apiService = ApiService(
        client: MockClient(
          (_) async => _jsonResponse({
            'success': true,
            'data': {'id': 'P001'},
          }),
        ),
      );

      await expectLater(
        apiService.getList('http://localhost/pelanggan.php'),
        throwsA(
          isA<ApiException>().having(
            (error) => error.message,
            'message',
            'Data API harus berbentuk List',
          ),
        ),
      );
    });
  });

  group('Provider', () {
    test('CustomerProvider: loading, success, pencarian, dan reload', () async {
      final completer = Completer<List<Pelanggan>>();
      final provider = CustomerProvider(
        service: _PendingCustomerService(completer.future),
      );

      var notifikasi = 0;
      provider.addListener(() => notifikasi++);

      final future = provider.loadPelanggan();
      expect(provider.isLoading, isTrue);
      expect(provider.errorMessage, isNull);

      completer.complete(const [_nadia, _budi]);
      await future;

      expect(provider.isLoading, isFalse);
      expect(provider.pelanggan, [_nadia, _budi]);
      expect(provider.cariPelanggan('NADIA'), [_nadia]);
      expect(provider.cariPelanggan('081322'), [_budi]);
      expect(provider.cariPelanggan('melati'), [_nadia]);
      expect(notifikasi, greaterThan(0));

      final providerReload = CustomerProvider(
        service: FakeCustomerService(const [_nadia, _budi]),
      );
      await providerReload.loadPelanggan();
      await providerReload.loadPelanggan();

      expect(providerReload.pelanggan, [_nadia, _budi]);
    });

    test('CustomerProvider: tambah, ubah, dan hapus pelanggan', () async {
      final service = FakeCustomerService(const [_nadia, _budi]);
      final provider = CustomerProvider(service: service);
      await provider.loadPelanggan();

      final baru = await provider.tambahPelanggan(
        const Pelanggan(
          id: '',
          nama: 'Rani Permata',
          nomorWhatsApp: '081298765432',
        ),
      );

      expect(service.tambahCount, 1);
      expect(baru.id, isNotEmpty);
      expect(provider.cariPelanggan('rani'), [baru]);

      final diubah = await provider.ubahPelanggan(
        Pelanggan(
          id: baru.id,
          nama: 'Rani Amalia',
          nomorWhatsApp: '081298765433',
          alamat: 'Jl. Flamboyan No. 2',
        ),
      );

      expect(service.ubahCount, 1);
      expect(diubah.nama, 'Rani Amalia');
      expect(
        provider.pelanggan.firstWhere((item) => item.id == baru.id).nama,
        'Rani Amalia',
      );

      await provider.hapusPelanggan(baru.id);

      expect(service.hapusCount, 1);
      expect(service.terakhirDihapus, baru.id);
      expect(provider.pelanggan.any((item) => item.id == baru.id), isFalse);
    });

    test('CustomerProvider: error menampilkan pesan yang sesuai', () async {
      final provider = CustomerProvider(
        service: FakeCustomerService(
          const [],
          error: const ApiException('Periksa koneksi internet'),
        ),
      );

      await provider.loadPelanggan();

      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, 'Periksa koneksi internet');
      expect(provider.pelanggan, isEmpty);
    });

    test('ServiceProvider: success dan error', () async {
      final provider = ServiceProvider(service: FakeLaundryService(_layanan));

      await provider.loadLayanan();

      expect(provider.isLoading, isFalse);
      expect(provider.errorMessage, isNull);
      expect(provider.layanan, _layanan);

      final gagal = ServiceProvider(
        service: FakeLaundryService(
          const [],
          error: const ApiException('Server terlalu lama merespons'),
        ),
      );

      await gagal.loadLayanan();

      expect(gagal.errorMessage, 'Server terlalu lama merespons');
      expect(gagal.layanan, isEmpty);
    });

    test('ServiceProvider: tambah, ubah, dan hapus layanan', () async {
      final service = FakeLaundryService(_layanan);
      final provider = ServiceProvider(service: service);
      await provider.loadLayanan();

      final baru = await provider.tambahLayanan(
        const Layanan(
          id: '',
          nama: 'Karpet',
          satuan: 'pcs',
          hargaReguler: 15000,
          hargaExpress: 20000,
        ),
      );

      expect(service.tambahCount, 1);
      expect(baru.id, isNotEmpty);
      expect(provider.layanan.any((item) => item.nama == 'Karpet'), isTrue);

      final diubah = await provider.ubahLayanan(
        Layanan(
          id: baru.id,
          nama: 'Karpet Tebal',
          satuan: 'pcs',
          hargaReguler: 18000,
          hargaExpress: 24000,
        ),
      );

      expect(service.ubahCount, 1);
      expect(diubah.nama, 'Karpet Tebal');
      expect(
        provider.layanan.firstWhere((item) => item.id == baru.id).hargaExpress,
        24000,
      );

      await provider.hapusLayanan(baru.id);

      expect(service.hapusCount, 1);
      expect(service.terakhirDihapus, baru.id);
      expect(provider.layanan.any((item) => item.id == baru.id), isFalse);
    });
  });

  group('Integrasi layar', () {
    testWidgets('CustomerApiDemoScreen menampilkan data dari FutureBuilder', (
      tester,
    ) async {
      await _pump(
        tester,
        MaterialApp(
          home: CustomerApiDemoScreen(
            service: FakeCustomerService(const [_nadia, _budi, _umum]),
          ),
        ),
      );

      expect(find.text('Data Pelanggan'), findsOneWidget);
      expect(find.text('Nadia Putri'), findsOneWidget);
      expect(find.text('081200001234'), findsOneWidget);
      expect(find.text('Tanpa nomor WhatsApp'), findsOneWidget);
    });

    testWidgets(
      'CustomerScreen menampilkan error lalu berhasil setelah retry',
      (tester) async {
        final provider = CustomerProvider(
          service: _FlakyCustomerService(const [_nadia]),
        );

        await _pump(
          tester,
          ChangeNotifierProvider<CustomerProvider>.value(
            value: provider,
            child: const MaterialApp(home: CustomerScreen()),
          ),
        );

        expect(find.byType(ApiErrorWidget), findsOneWidget);
        expect(find.text('Periksa koneksi internet'), findsOneWidget);

        await tester.tap(find.text('Coba Lagi'));
        await tester.pumpAndSettle();

        expect(find.byType(ApiErrorWidget), findsNothing);
        expect(find.text('Nadia Putri'), findsOneWidget);
      },
    );

    testWidgets('TransactionListScreen menampilkan riwayat transaksi', (
      tester,
    ) async {
      await _pump(
        tester,
        MaterialApp(
          home: TransactionListScreen(
            service: FakeTransactionService(_transaksi),
          ),
        ),
      );

      expect(find.text('Riwayat Transaksi'), findsOneWidget);
      expect(find.text('INV-001'), findsOneWidget);
      expect(find.text('Nadia Putri'), findsOneWidget);
      expect(find.text('Rp43.000'), findsOneWidget);
      expect(find.text('Dicuci'), findsOneWidget);
      expect(find.text('INV-002'), findsOneWidget);
      expect(find.text('Budi Santoso'), findsOneWidget);
      expect(find.text('Rp25.000'), findsOneWidget);
      expect(find.text('Siap Diambil'), findsOneWidget);
      expect(find.text('Dibayar: Rp43.000'), findsOneWidget);
      expect(find.text('Sisa Tagihan: Rp0'), findsOneWidget);
      expect(find.text('Dibayar: Rp10.000'), findsOneWidget);
      expect(find.text('Sisa Tagihan: Rp15.000'), findsOneWidget);
      expect(find.text('Bayar Sisa'), findsOneWidget);
    });

    testWidgets('TransactionListScreen menampilkan error dan retry', (
      tester,
    ) async {
      final service = _FlakyTransactionService(_transaksi);

      await _pump(
        tester,
        MaterialApp(home: TransactionListScreen(service: service)),
      );

      expect(find.byType(ApiErrorWidget), findsOneWidget);
      expect(find.text('Server sedang mengalami gangguan'), findsOneWidget);

      await tester.tap(find.text('Coba Lagi'));
      await tester.pumpAndSettle();

      expect(find.byType(ApiErrorWidget), findsNothing);
      expect(find.text('INV-001'), findsOneWidget);
    });

    testWidgets('TransactionListScreen menampilkan state kosong', (
      tester,
    ) async {
      await _pump(
        tester,
        MaterialApp(
          home: TransactionListScreen(
            service: FakeTransactionService(const []),
          ),
        ),
      );

      expect(find.text('Belum ada riwayat transaksi'), findsOneWidget);
    });
  });
}
