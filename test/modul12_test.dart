import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:smart_laundry/models/item_laundry.dart';
import 'package:smart_laundry/models/layanan.dart';
import 'package:smart_laundry/models/pelanggan.dart';
import 'package:smart_laundry/models/transaksi.dart';
import 'package:smart_laundry/providers/customer_provider.dart';
import 'package:smart_laundry/providers/service_provider.dart';
import 'package:smart_laundry/providers/transaction_provider.dart';
import 'package:smart_laundry/screens/add_customer_screen.dart';
import 'package:smart_laundry/screens/customer_management_screen.dart';
import 'package:smart_laundry/screens/payment_screen.dart';
import 'package:smart_laundry/screens/pelunasan_screen.dart';
import 'package:smart_laundry/screens/service_form_screen.dart';
import 'package:smart_laundry/screens/service_management_screen.dart';
import 'package:smart_laundry/screens/transaction_list_screen.dart';
import 'package:smart_laundry/screens/transaction_success_screen.dart';
import 'package:smart_laundry/services/api_service.dart';
import 'package:smart_laundry/widgets/customer_card.dart';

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

Transaksi _transaksi({
  String id = '1',
  String invoice = 'INV-000001',
  String namaPelanggan = 'Nadia Putri',
  int subtotal = 32000,
  int diskon = 0,
  int total = 32000,
  int dibayar = 0,
  int sisa = 32000,
  String statusLaundry = 'Diterima',
  String statusPembayaran = 'Belum Bayar',
}) {
  return Transaksi(
    id: id,
    invoice: invoice,
    namaPelanggan: namaPelanggan,
    subtotal: subtotal,
    diskon: diskon,
    total: total,
    dibayar: dibayar,
    sisa: sisa,
    statusLaundry: statusLaundry,
    statusPembayaran: statusPembayaran,
  );
}

TransactionProvider _draftProvider() {
  final provider = TransactionProvider();
  provider.pilihPelanggan(_nadia);
  provider.tambahItem(
    ItemLaundry(
      id: 'I1',
      layanan: _layanan[0],
      durasi: 'Reguler',
      jumlah: 4,
      harga: 8000,
    ),
  );
  provider.ubahEstimasi(DateTime(2030, 1, 1, 17));
  return provider;
}

Future<void> _pump(
  WidgetTester tester,
  Widget widget, {
  Size size = const Size(500, 1200),
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(widget);
  await tester.pumpAndSettle();
}

Widget _denganProvider(
  Widget child, {
  TransactionProvider? transactionProvider,
  CustomerProvider? customerProvider,
  ServiceProvider? serviceProvider,
}) {
  return MultiProvider(
    providers: [
      if (transactionProvider != null)
        ChangeNotifierProvider<TransactionProvider>.value(
          value: transactionProvider,
        ),
      if (customerProvider != null)
        ChangeNotifierProvider<CustomerProvider>.value(value: customerProvider),
      if (serviceProvider != null)
        ChangeNotifierProvider<ServiceProvider>.value(value: serviceProvider),
    ],
    child: child,
  );
}

Finder _fieldBerlabel(String label) {
  return find.ancestor(of: find.text(label), matching: find.byType(TextField));
}

Finder _menuPadaCard(Finder card) {
  return find.descendant(
    of: card,
    matching: find.byType(PopupMenuButton<String>),
  );
}

Future<void> _bukaPembayaran(
  WidgetTester tester, {
  required FakeTransactionService service,
  required TransactionProvider provider,
}) async {
  await _pump(
    tester,
    _denganProvider(
      MaterialApp(
        home: const Scaffold(body: Center(child: Text('Dashboard Stub'))),
        routes: {'/payment': (_) => PaymentScreen(service: service)},
      ),
      transactionProvider: provider,
    ),
  );

  final navigator = tester.state<NavigatorState>(find.byType(Navigator));
  navigator.pushNamed('/payment');
  await tester.pumpAndSettle();
}

void main() {
  group('ApiService Modul 12', () {
    test(
      'PUT, DELETE, query params, JSON body, status 422, dan error jaringan',
      () async {
        final dilihat = <http.Request>[];
        final api = ApiService(
          client: MockClient((request) async {
            dilihat.add(request);

            if (request.method == 'PUT') {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'message': 'Pelanggan berhasil diperbarui',
                  'data': {'id': 'P001', 'nama': 'Budi'},
                }),
                200,
                headers: const {'content-type': 'application/json'},
              );
            }

            if (request.method == 'DELETE') {
              return http.Response(
                jsonEncode({
                  'success': true,
                  'message': 'Pelanggan berhasil dihapus',
                  'data': null,
                }),
                200,
                headers: const {'content-type': 'application/json'},
              );
            }

            return http.Response(
              jsonEncode({
                'success': false,
                'message': 'Nama harus terdiri dari 3-100 karakter',
                'data': null,
              }),
              422,
              headers: const {'content-type': 'application/json'},
            );
          }),
        );

        final put = await api.put(
          'http://localhost:8000/pelanggan.php',
          {'nama': 'Budi'},
          queryParameters: {'id': 'P001'},
        );

        expect((put as Map)['id'], 'P001');
        expect(dilihat[0].method, 'PUT');
        expect(dilihat[0].url.queryParameters['id'], 'P001');
        expect(jsonDecode(dilihat[0].body)['nama'], 'Budi');

        await api.delete(
          'http://localhost:8000/pelanggan.php',
          queryParameters: {'id': 'P001'},
        );

        expect(dilihat[1].method, 'DELETE');
        expect(dilihat[1].url.queryParameters['id'], 'P001');

        await expectLater(
          api.post('http://localhost:8000/pelanggan.php', {'nama': ''}),
          throwsA(
            isA<ApiException>()
                .having(
                  (e) => e.message,
                  'message',
                  'Nama harus terdiri dari 3-100 karakter',
                )
                .having((e) => e.statusCode, 'statusCode', 422),
          ),
        );

        expect(dilihat[2].method, 'POST');
        expect(jsonDecode(dilihat[2].body)['nama'], '');

        final offline = ApiService(
          client: MockClient((request) async {
            throw http.ClientException('Tidak ada koneksi', request.url);
          }),
        );

        await expectLater(
          offline.getList('http://localhost:8000/pelanggan.php'),
          throwsA(
            isA<ApiException>()
                .having((e) => e.statusCode, 'statusCode', 0)
                .having(
                  (e) => e.message,
                  'message',
                  'Periksa koneksi internet',
                ),
          ),
        );
      },
    );
  });

  group('Draft transaksi', () {
    test('buatRequestId dan formatTanggalMysql', () {
      final id1 = buatRequestId();
      final id2 = buatRequestId();

      expect(id1, matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(id2, matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(id1, isNot(id2));
      expect(
        formatTanggalMysql(DateTime(2030, 1, 2, 3, 4, 5)),
        '2030-01-02 03:04:05',
      );
    });

    test('payload konsisten, request ID stabil, dan reset membuat ID baru', () {
      final provider = _draftProvider();
      provider.ubahCatatan('  Pisahkan pakaian putih  ');
      provider.ubahEstimasi(DateTime(2030, 1, 1, 17, 0, 5));

      final idAwal = provider.requestId;
      expect(idAwal, matches(RegExp(r'^[0-9a-f]{32}$')));

      final payload = provider.buatPayloadTransaksi(
        diskon: 3000,
        jenisPembayaran: 'DP',
        metode: 'Tunai',
        nominal: 10000,
      );

      expect(payload['request_id'], idAwal);
      expect(payload['pelanggan_id'], 'P001');
      expect(payload['estimasi_selesai'], '2030-01-01 17:00:05');
      expect(payload['catatan'], 'Pisahkan pakaian putih');
      expect(payload['diskon'], 3000);

      final items = payload['items'] as List<dynamic>;
      expect(items, hasLength(1));
      final item = items.first as Map<String, dynamic>;
      expect(item['layanan_id'], 'L001');
      expect(item['durasi'], 'Reguler');
      expect(item['jumlah'], 4.0);
      expect(item['harga'], 8000);
      expect(item['catatan'], isNull);

      final pembayaran = payload['pembayaran'] as Map<String, dynamic>;
      expect(pembayaran['jenis'], 'DP');
      expect(pembayaran['metode'], 'Tunai');
      expect(pembayaran['nominal'], 10000);

      final payloadNanti = provider.buatPayloadTransaksi(
        diskon: 0,
        jenisPembayaran: 'Bayar Nanti',
        metode: 'QRIS',
        nominal: 0,
      );

      expect(payloadNanti['request_id'], idAwal);
      final bayarNanti = payloadNanti['pembayaran'] as Map<String, dynamic>;
      expect(bayarNanti['jenis'], 'Bayar Nanti');
      expect(bayarNanti['nominal'], 0);
      expect(bayarNanti['metode'], isNull);

      provider.reset();

      expect(provider.pelanggan, isNull);
      expect(provider.items, isEmpty);
      expect(provider.catatan, '');
      expect(provider.estimasiSelesai, isNull);
      expect(provider.requestId, isNot(idAwal));
    });
  });

  group('PaymentScreen', () {
    testWidgets(
      'Lunas: validasi uang diterima, kirim payload, reset, dan kembali ke dashboard',
      (tester) async {
        final service = FakeTransactionService(
          const [],
          hasilSimpan: _transaksi(
            dibayar: 32000,
            sisa: 0,
            statusPembayaran: 'Lunas',
          ),
        );
        final provider = _draftProvider();
        final requestIdAwal = provider.requestId;

        await _bukaPembayaran(tester, service: service, provider: provider);

        expect(find.byType(PaymentScreen), findsOneWidget);
        expect(find.text('Nadia Putri'), findsOneWidget);
        expect(find.text('Rp32.000'), findsWidgets);

        await tester.tap(find.byKey(const Key('simpan-transaksi-button')));
        await tester.pumpAndSettle();

        expect(find.text('Uang diterima wajib diisi.'), findsOneWidget);
        expect(service.payloadTerakhir, isNull);
        expect(find.byType(TransactionSuccessScreen), findsNothing);

        await tester.enterText(_fieldBerlabel('Uang Diterima (Rp)'), '50000');
        await tester.pump();

        expect(find.text('Rp18.000'), findsOneWidget);

        await tester.tap(find.byKey(const Key('simpan-transaksi-button')));
        await tester.pumpAndSettle();

        final payload = service.payloadTerakhir;
        expect(payload, isNotNull);
        expect(payload!['request_id'], requestIdAwal);
        expect(payload['pelanggan_id'], 'P001');
        expect(payload['diskon'], 0);
        expect(payload['estimasi_selesai'], '2030-01-01 17:00:00');
        final pembayaran = payload['pembayaran'] as Map<String, dynamic>;
        expect(pembayaran['jenis'], 'Lunas');
        expect(pembayaran['metode'], 'Tunai');
        expect(pembayaran['nominal'], 32000);

        expect(find.byType(TransactionSuccessScreen), findsOneWidget);
        expect(find.text('INV-000001'), findsOneWidget);
        expect(find.text('Total'), findsOneWidget);
        expect(find.text('Dibayar'), findsOneWidget);
        expect(find.text('Sisa Tagihan'), findsOneWidget);
        expect(find.text('Status Pembayaran'), findsOneWidget);
        expect(find.text('Lunas'), findsOneWidget);
        expect(provider.pelanggan, isNull);
        expect(provider.items, isEmpty);

        await tester.tap(find.byKey(const Key('kembali-ke-dashboard-button')));
        await tester.pumpAndSettle();

        expect(find.text('Dashboard Stub'), findsOneWidget);
        expect(find.byType(TransactionSuccessScreen), findsNothing);
        expect(find.byType(PaymentScreen), findsNothing);
      },
    );

    testWidgets('DP, diskon, validasi nominal, Transfer, dan Bayar Nanti', (
      tester,
    ) async {
      final service = FakeTransactionService(
        const [],
        hasilSimpan: _transaksi(
          total: 30000,
          sisa: 30000,
          statusPembayaran: 'Belum Bayar',
        ),
      );
      final provider = _draftProvider();

      await _bukaPembayaran(tester, service: service, provider: provider);

      await tester.enterText(_fieldBerlabel('Diskon (Rp)'), '2000');
      await tester.pump();
      expect(find.text('Rp30.000'), findsWidgets);

      await tester.tap(find.text('DP'));
      await tester.pump();

      await tester.enterText(_fieldBerlabel('Nominal DP (Rp)'), '30000');
      await tester.pump();
      expect(
        find.text(
          'Nominal DP harus lebih dari 0 dan kurang dari total tagihan.',
        ),
        findsOneWidget,
      );

      await tester.enterText(_fieldBerlabel('Uang Diterima (Rp)'), '50000');
      await tester.pump();
      await tester.tap(find.byKey(const Key('simpan-transaksi-button')));
      await tester.pumpAndSettle();

      expect(
        find.text('Nominal DP harus kurang dari total tagihan.'),
        findsOneWidget,
      );
      expect(service.payloadTerakhir, isNull);

      await tester.enterText(_fieldBerlabel('Nominal DP (Rp)'), '10000');
      await tester.enterText(_fieldBerlabel('Uang Diterima (Rp)'), '15000');
      await tester.tap(find.text('Transfer'));
      await tester.pump();

      expect(find.text('Rp10.000'), findsOneWidget);
      expect(find.text('Rp5.000'), findsOneWidget);
      expect(find.text('Rp20.000'), findsOneWidget);
      expect(find.text('DP'), findsNWidgets(2));

      await tester.tap(find.text('Bayar Nanti'));
      await tester.pump();

      expect(_fieldBerlabel('Uang Diterima (Rp)'), findsNothing);
      expect(find.text('Rp30.000'), findsWidgets);
      expect(find.text('Belum Bayar'), findsOneWidget);
      expect(find.text('Simpan Transaksi'), findsOneWidget);

      await tester.tap(find.byKey(const Key('simpan-transaksi-button')));
      await tester.pumpAndSettle();

      final payload = service.payloadTerakhir;
      expect(payload, isNotNull);
      expect(payload!['diskon'], 2000);
      final pembayaran = payload['pembayaran'] as Map<String, dynamic>;
      expect(pembayaran['jenis'], 'Bayar Nanti');
      expect(pembayaran['nominal'], 0);
      expect(pembayaran['metode'], isNull);
      expect(find.byType(TransactionSuccessScreen), findsOneWidget);
    });

    testWidgets(
      'error jaringan mengunci tombol dan mempertahankan request ID yang sama',
      (tester) async {
        final service = FakeTransactionService(
          const [],
          simpanError: const ApiException('Koneksi terputus'),
        );
        final provider = _draftProvider();
        final requestId = provider.requestId;

        await _bukaPembayaran(tester, service: service, provider: provider);

        await tester.enterText(_fieldBerlabel('Uang Diterima (Rp)'), '50000');
        await tester.tap(find.byKey(const Key('simpan-transaksi-button')));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Koneksi ke server terputus'),
          findsOneWidget,
        );
        expect(
          find.textContaining('Periksa Riwayat Transaksi'),
          findsOneWidget,
        );
        expect(find.byType(TransactionSuccessScreen), findsNothing);

        final tombol = tester.widget<ElevatedButton>(
          find.byKey(const Key('simpan-transaksi-button')),
        );
        expect(tombol.onPressed, isNull);
        expect(service.payloadTerakhir, isNotNull);
        expect(service.payloadTerakhir!['request_id'], requestId);
        expect(provider.requestId, requestId);
        expect(provider.pelanggan, isNotNull);
      },
    );
  });

  group('Riwayat dan Pelunasan', () {
    testWidgets(
      'Bayar Sisa membuka pelunasan, memvalidasi, memperbarui sisa, dan lunas',
      (tester) async {
        late FakeTransactionService service;
        final awal = _transaksi(
          subtotal: 25000,
          total: 25000,
          dibayar: 5000,
          sisa: 20000,
          statusLaundry: 'Siap Diambil',
          statusPembayaran: 'DP',
        );

        service = FakeTransactionService(
          [awal],
          onTambahPembayaran: (transaksiId, metode, nominal) {
            final index = service.data.indexWhere(
              (item) => item.id == transaksiId,
            );
            final lama = service.data[index];
            final dibayarBaru = lama.dibayar + nominal;
            final sisaBaru = lama.sisa - nominal;

            service.data[index] = _transaksi(
              id: lama.id,
              invoice: lama.invoice,
              namaPelanggan: lama.namaPelanggan,
              subtotal: lama.subtotal,
              diskon: lama.diskon,
              total: lama.total,
              dibayar: dibayarBaru,
              sisa: sisaBaru,
              statusLaundry: lama.statusLaundry,
              statusPembayaran: sisaBaru == 0 ? 'Lunas' : 'DP',
            );
          },
        );

        await _pump(
          tester,
          MaterialApp(home: TransactionListScreen(service: service)),
        );

        expect(find.text('INV-000001'), findsOneWidget);
        expect(find.text('Dibayar: Rp5.000'), findsOneWidget);
        expect(find.text('Sisa Tagihan: Rp20.000'), findsOneWidget);
        expect(find.text('DP'), findsOneWidget);
        expect(find.text('Bayar Sisa'), findsOneWidget);

        await tester.tap(find.text('Bayar Sisa'));
        await tester.pumpAndSettle();

        expect(find.byType(PelunasanScreen), findsOneWidget);
        expect(find.text('Pelunasan Transaksi'), findsOneWidget);
        final nominalField = find.byType(TextField);
        expect(
          tester.widget<TextField>(nominalField).controller!.text,
          '20000',
        );

        await tester.enterText(nominalField, '25000');
        await tester.tap(find.byKey(const Key('simpan-pembayaran-button')));
        await tester.pumpAndSettle();
        expect(
          find.text('Nominal melebihi sisa tagihan (Rp20.000).'),
          findsOneWidget,
        );
        expect(service.transaksiIdTerakhir, isNull);

        await tester.enterText(find.byType(TextField), '0');
        await tester.tap(find.byKey(const Key('simpan-pembayaran-button')));
        await tester.pumpAndSettle();
        expect(
          find.text('Nominal pembayaran harus lebih dari 0.'),
          findsOneWidget,
        );
        expect(service.transaksiIdTerakhir, isNull);

        await tester.enterText(find.byType(TextField), '10000');
        await tester.tap(find.text('QRIS'));
        await tester.pump();
        await tester.tap(find.byKey(const Key('simpan-pembayaran-button')));
        await tester.pumpAndSettle();

        expect(find.byType(PelunasanScreen), findsNothing);
        expect(service.transaksiIdTerakhir, '1');
        expect(service.metodeTerakhir, 'QRIS');
        expect(service.nominalTerakhir, 10000);
        expect(find.text('Pembayaran berhasil disimpan'), findsOneWidget);
        expect(find.text('Dibayar: Rp15.000'), findsOneWidget);
        expect(find.text('Sisa Tagihan: Rp10.000'), findsOneWidget);
        expect(find.text('Bayar Sisa'), findsOneWidget);
        expect(service.getTransaksiCount, 2);

        await tester.tap(find.text('Bayar Sisa'));
        await tester.pumpAndSettle();

        expect(find.byType(PelunasanScreen), findsOneWidget);
        expect(
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
          '10000',
        );

        await tester.tap(find.byKey(const Key('simpan-pembayaran-button')));
        await tester.pumpAndSettle();

        expect(find.byType(PelunasanScreen), findsNothing);
        expect(service.metodeTerakhir, 'Tunai');
        expect(service.nominalTerakhir, 10000);
        expect(find.text('Lunas'), findsOneWidget);
        expect(find.text('Bayar Sisa'), findsNothing);
        expect(find.text('Sisa Tagihan: Rp0'), findsOneWidget);
        expect(service.getTransaksiCount, 3);
      },
    );

    testWidgets('PelunasanScreen menampilkan error server dan tetap terbuka', (
      tester,
    ) async {
      final transaksi = _transaksi(
        total: 25000,
        dibayar: 5000,
        sisa: 20000,
        statusPembayaran: 'DP',
      );
      final service = FakeTransactionService(
        [transaksi],
        pembayaranError: const ApiException(
          'Pembayaran melebihi sisa tagihan',
          422,
        ),
      );

      await _pump(
        tester,
        MaterialApp(
          home: PelunasanScreen(transaksi: transaksi, service: service),
        ),
      );

      await tester.tap(find.byKey(const Key('simpan-pembayaran-button')));
      await tester.pumpAndSettle();

      expect(find.byType(PelunasanScreen), findsOneWidget);
      expect(find.text('Pembayaran melebihi sisa tagihan'), findsOneWidget);
      expect(service.nominalTerakhir, 20000);
    });
  });

  group('Manajemen Pelanggan', () {
    testWidgets('cari, tambah, edit, hapus, dan UMUM tidak dapat diubah', (
      tester,
    ) async {
      final service = FakeCustomerService([_nadia, _budi, _umum]);
      final provider = CustomerProvider(service: service);

      await _pump(
        tester,
        _denganProvider(
          const MaterialApp(home: CustomerManagementScreen()),
          customerProvider: provider,
        ),
      );

      expect(find.text('Manajemen Pelanggan'), findsOneWidget);
      expect(find.text('Nadia Putri'), findsOneWidget);
      expect(find.text('Budi Santoso'), findsOneWidget);
      expect(find.text('Pelanggan Umum'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'budi');
      await tester.pumpAndSettle();
      expect(find.text('Nadia Putri'), findsNothing);
      expect(find.text('Budi Santoso'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, '');
      await tester.pumpAndSettle();

      final umumCard = find.ancestor(
        of: find.text('Pelanggan Umum'),
        matching: find.byType(CustomerCard),
      );
      await tester.tap(_menuPadaCard(umumCard));
      await tester.pumpAndSettle();

      final menuUmum = tester
          .widgetList<PopupMenuItem<String>>(
            find.byWidgetPredicate((widget) => widget is PopupMenuItem<String>),
          )
          .toList();
      expect(menuUmum, hasLength(2));
      for (final item in menuUmum) {
        expect(item.enabled, isFalse);
      }

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tambah Pelanggan'));
      await tester.pumpAndSettle();
      expect(find.byType(AddCustomerScreen), findsOneWidget);
      expect(find.text('Tambah Pelanggan'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Rani Permata');
      await tester.enterText(find.byType(TextFormField).at(1), '081298765432');
      await tester.enterText(
        find.byType(TextFormField).at(2),
        'Jl. Flamboyan No. 1',
      );
      await tester.tap(find.text('Gunakan Pelanggan'));
      await tester.pumpAndSettle();

      expect(find.byType(AddCustomerScreen), findsNothing);
      expect(service.tambahCount, 1);
      expect(find.text('Rani Permata'), findsOneWidget);
      expect(find.text('Pelanggan berhasil ditambahkan'), findsOneWidget);

      await tester.tap(find.text('Rani Permata'));
      await tester.pumpAndSettle();

      expect(find.byType(AddCustomerScreen), findsOneWidget);
      expect(find.text('Edit Pelanggan'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text,
        'Rani Permata',
      );

      await tester.enterText(find.byType(TextFormField).at(0), 'Rani Amalia');
      await tester.tap(find.text('Simpan Perubahan'));
      await tester.pumpAndSettle();

      expect(find.byType(AddCustomerScreen), findsNothing);
      expect(service.ubahCount, 1);
      expect(find.text('Rani Amalia'), findsOneWidget);
      expect(find.text('Rani Permata'), findsNothing);
      expect(find.text('Pelanggan berhasil diperbarui'), findsOneWidget);

      final raniCard = find.ancestor(
        of: find.text('Rani Amalia'),
        matching: find.byType(CustomerCard),
      );
      await tester.tap(_menuPadaCard(raniCard));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(find.text('Hapus Pelanggan'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
      await tester.pumpAndSettle();

      expect(service.hapusCount, 1);
      expect(find.text('Rani Amalia'), findsNothing);
      expect(find.text('Pelanggan berhasil dihapus'), findsOneWidget);
    });

    testWidgets('AddCustomerScreen menampilkan error simpan dari server', (
      tester,
    ) async {
      final service = FakeCustomerService([
        _nadia,
      ], saveError: const ApiException('Nomor WhatsApp sudah terdaftar', 409));
      final provider = CustomerProvider(service: service);

      await _pump(
        tester,
        _denganProvider(
          MaterialApp(
            home: Builder(
              builder: (context) {
                return Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AddCustomerScreen(),
                          ),
                        );
                      },
                      child: const Text('Buka Form'),
                    ),
                  ),
                );
              },
            ),
          ),
          customerProvider: provider,
        ),
      );

      await tester.tap(find.text('Buka Form'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'Rani Permata');
      await tester.enterText(find.byType(TextFormField).at(1), '081298765432');
      await tester.tap(find.text('Gunakan Pelanggan'));
      await tester.pumpAndSettle();

      expect(find.byType(AddCustomerScreen), findsOneWidget);
      expect(find.text('Nomor WhatsApp sudah terdaftar'), findsOneWidget);
      expect(find.text('Gunakan Pelanggan'), findsOneWidget);
      expect(provider.pelanggan, isEmpty);
    });
  });

  group('Master Layanan', () {
    testWidgets('tambah dengan validasi harga, edit, dan hapus layanan', (
      tester,
    ) async {
      final service = FakeLaundryService(_layanan);
      final provider = ServiceProvider(service: service);

      await _pump(
        tester,
        _denganProvider(
          const MaterialApp(home: ServiceManagementScreen()),
          serviceProvider: provider,
        ),
      );

      expect(find.text('Master Layanan'), findsOneWidget);
      expect(find.text('Cuci Setrika'), findsOneWidget);
      expect(find.text('Bedcover'), findsOneWidget);
      expect(find.text('Reguler Rp8.000'), findsOneWidget);

      await tester.tap(find.text('Tambah Layanan'));
      await tester.pumpAndSettle();

      expect(find.byType(ServiceFormScreen), findsOneWidget);
      expect(find.text('Tambah Layanan'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Karpet');
      await tester.enterText(find.byType(TextFormField).at(1), '0');
      await tester.tap(find.text('Simpan Layanan'));
      await tester.pumpAndSettle();

      expect(find.text('Harga reguler harus lebih dari 0'), findsOneWidget);
      expect(find.text('Harga express wajib diisi'), findsOneWidget);
      expect(find.byType(ServiceFormScreen), findsOneWidget);
      expect(service.tambahCount, 0);

      await tester.enterText(find.byType(TextFormField).at(1), '15000');
      await tester.enterText(find.byType(TextFormField).at(2), '20000');
      await tester.tap(find.text('pcs'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Simpan Layanan'));
      await tester.pumpAndSettle();

      expect(find.byType(ServiceFormScreen), findsNothing);
      expect(service.tambahCount, 1);
      expect(
        provider.layanan.any(
          (item) =>
              item.nama == 'Karpet' &&
              item.satuan == 'pcs' &&
              item.hargaReguler == 15000 &&
              item.hargaExpress == 20000,
        ),
        isTrue,
      );
      expect(find.text('Karpet'), findsOneWidget);
      expect(find.text('Reguler Rp15.000'), findsOneWidget);
      expect(find.text('Express Rp20.000'), findsOneWidget);

      var karpetCard = find.ancestor(
        of: find.text('Karpet'),
        matching: find.byType(Card),
      );
      await tester.tap(_menuPadaCard(karpetCard));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();

      expect(find.byType(ServiceFormScreen), findsOneWidget);
      expect(find.text('Edit Layanan'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text,
        'Karpet',
      );
      expect(
        tester.widget<TextField>(find.byType(TextField).at(1)).controller!.text,
        '15000',
      );
      expect(
        tester.widget<TextField>(find.byType(TextField).at(2)).controller!.text,
        '20000',
      );

      await tester.enterText(find.byType(TextFormField).at(2), '25000');
      await tester.tap(find.text('Simpan Perubahan'));
      await tester.pumpAndSettle();

      expect(find.byType(ServiceFormScreen), findsNothing);
      expect(service.ubahCount, 1);
      expect(
        provider.layanan
            .firstWhere((item) => item.nama == 'Karpet')
            .hargaExpress,
        25000,
      );
      expect(find.text('Karpet'), findsOneWidget);
      expect(find.text('Express Rp25.000'), findsOneWidget);

      karpetCard = find.ancestor(
        of: find.text('Karpet'),
        matching: find.byType(Card),
      );
      await tester.tap(_menuPadaCard(karpetCard));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();

      expect(find.text('Hapus Layanan'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
      await tester.pumpAndSettle();

      expect(service.hapusCount, 1);
      expect(provider.layanan.any((item) => item.nama == 'Karpet'), isFalse);
      expect(find.text('Karpet'), findsNothing);
      expect(find.text('Layanan berhasil dinonaktifkan'), findsOneWidget);
    });
  });
}
