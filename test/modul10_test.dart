import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_laundry/models/item_laundry.dart';
import 'package:smart_laundry/models/layanan.dart';
import 'package:smart_laundry/models/pelanggan.dart';
import 'package:smart_laundry/providers/customer_provider.dart';
import 'package:smart_laundry/providers/service_provider.dart';
import 'package:smart_laundry/providers/transaction_provider.dart';
import 'package:smart_laundry/screens/add_service_screen.dart';
import 'package:smart_laundry/screens/dashboard_screen.dart';
import 'package:smart_laundry/screens/payment_screen.dart';
import 'package:smart_laundry/screens/payment_simulation_screen.dart';
import 'package:smart_laundry/screens/transaction_screen.dart';
import 'package:smart_laundry/utils/currency_formatter.dart';

import 'support/fake_services.dart';

const _nadia = Pelanggan(
  id: 'P001',
  nama: 'Nadia Putri',
  nomorWhatsApp: '081200001234',
);

Future<void> _pump(
  WidgetTester tester,
  Widget widget, {
  Size size = const Size(420, 1600),
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(widget);
  await tester.pumpAndSettle();
}

Widget _denganProvider(
  Widget child, {
  TransactionProvider? transactionProvider,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<TransactionProvider>.value(
        value: transactionProvider ?? TransactionProvider(),
      ),
      ChangeNotifierProvider<CustomerProvider>(
        create: (_) =>
            CustomerProvider(service: FakeCustomerService(const [_nadia])),
      ),
      ChangeNotifierProvider<ServiceProvider>(
        create: (_) =>
            ServiceProvider(service: FakeLaundryService(daftarLayanan)),
      ),
    ],
    child: child,
  );
}

ItemLaundry _buatItem({
  required String id,
  required Layanan layanan,
  String durasi = 'Reguler',
  double jumlah = 1,
  String? catatan,
}) {
  return ItemLaundry(
    id: id,
    layanan: layanan,
    durasi: durasi,
    jumlah: jumlah,
    harga: layanan.getHarga(durasi),
    catatan: catatan,
  );
}

void main() {
  group('Model, formatter, dan TransactionProvider', () {
    test('formatRupiah memformat nominal dengan titik ribuan', () {
      expect(formatRupiah(0), 'Rp0');
      expect(formatRupiah(8000), 'Rp8.000');
      expect(formatRupiah(28000), 'Rp28.000');
      expect(formatRupiah(1500000), 'Rp1.500.000');
    });

    test('Layanan.getHarga dan ItemLaundry.subtotal', () {
      final cuciSetrika = daftarLayanan.first;

      expect(cuciSetrika.getHarga('Reguler'), 8000);
      expect(cuciSetrika.getHarga('Express'), 12000);

      final item = _buatItem(id: 'I1', layanan: cuciSetrika, jumlah: 3.5);

      expect(item.subtotal, 28000);

      final bedcover = daftarLayanan.firstWhere((l) => l.id == 'L004');
      final itemBedcover = _buatItem(
        id: 'I2',
        layanan: bedcover,
        durasi: 'Express',
        jumlah: 2,
      );

      expect(itemBedcover.harga, 35000);
      expect(itemBedcover.subtotal, 70000);
    });

    test('TransactionProvider mengelola item, subtotal, dan reset', () {
      final provider = TransactionProvider();
      var notifikasi = 0;
      provider.addListener(() => notifikasi++);

      final cuciSetrika = daftarLayanan[0];
      final setrikaSaja = daftarLayanan[2];
      final item1 = _buatItem(
        id: 'I1',
        layanan: cuciSetrika,
        jumlah: 3.5,
        catatan: 'Pisahkan pakaian putih',
      );
      final item2 = _buatItem(id: 'I2', layanan: setrikaSaja, jumlah: 3);

      provider.pilihPelanggan(_nadia);
      expect(provider.pelanggan?.nama, 'Nadia Putri');

      provider.tambahItem(item1);
      provider.tambahItem(item2);
      expect(provider.jumlahItem, 2);
      expect(provider.subtotal, 43000);
      expect(provider.isEmpty, isFalse);

      final item1Baru = _buatItem(
        id: 'I1',
        layanan: cuciSetrika,
        jumlah: 4,
        catatan: 'Pisahkan pakaian putih',
      );
      provider.ubahItem(item1Baru);
      expect(provider.items.first.jumlah, 4);
      expect(provider.subtotal, 47000);

      provider.hapusItem('I2');
      expect(provider.jumlahItem, 1);
      expect(provider.subtotal, 32000);

      provider.ubahCatatan('Ambil sore');
      expect(provider.catatan, 'Ambil sore');

      final estimasi = DateTime(2026, 12, 20, 17);
      provider.ubahEstimasi(estimasi);
      expect(provider.estimasiSelesai, estimasi);

      expect(notifikasi, greaterThan(0));

      provider.reset();
      expect(provider.pelanggan, isNull);
      expect(provider.isEmpty, isTrue);
      expect(provider.subtotal, 0);
      expect(provider.catatan, '');
      expect(provider.estimasiSelesai, isNull);
    });
  });

  group('Halaman Tambah Layanan (Latihan 1 & 2)', () {
    testWidgets('berat 0,5 kg dan durasi mengubah harga serta subtotal', (
      tester,
    ) async {
      await _pump(
        tester,
        const MaterialApp(home: AddServiceScreen(daftarLayanan: daftarLayanan)),
      );

      expect(find.text('Pilih Layanan Laundry'), findsOneWidget);
      expect(find.text('1,0'), findsOneWidget);
      expect(find.text('Rp8.000'), findsNWidgets(2));

      final tambah = find.widgetWithIcon(IconButton, Icons.add);
      final kurangi = find.widgetWithIcon(IconButton, Icons.remove);

      for (var i = 0; i < 5; i++) {
        await tester.tap(tambah);
        await tester.pump();
      }

      expect(find.text('3,5'), findsOneWidget);
      expect(find.text('Rp28.000'), findsOneWidget);

      await tester.tap(find.text('Express'));
      await tester.pumpAndSettle();

      expect(find.text('Rp12.000'), findsOneWidget);
      expect(find.text('Rp42.000'), findsOneWidget);

      for (var i = 0; i < 6; i++) {
        await tester.tap(kurangi);
        await tester.pump();
      }

      expect(find.text('0,5'), findsOneWidget);
      expect(find.text('Rp6.000'), findsOneWidget);
    });

    testWidgets('layanan pcs memakai step 1 dan mereset jumlah', (
      tester,
    ) async {
      await _pump(
        tester,
        const MaterialApp(home: AddServiceScreen(daftarLayanan: daftarLayanan)),
      );

      await tester.tap(find.widgetWithIcon(IconButton, Icons.add));
      await tester.pump();
      expect(find.text('1,5'), findsOneWidget);

      await tester.tap(find.text('Bedcover'));
      await tester.pumpAndSettle();

      expect(find.text('Jumlah Barang (pcs)'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
      expect(find.text('Rp25.000'), findsNWidgets(2));

      final tambah = find.widgetWithIcon(IconButton, Icons.add);
      await tester.tap(tambah);
      await tester.pump();
      expect(find.text('2'), findsOneWidget);
      expect(find.text('Rp50.000'), findsOneWidget);

      await tester.tap(find.text('Express'));
      await tester.pumpAndSettle();
      expect(find.text('Rp35.000'), findsOneWidget);
      expect(find.text('Rp70.000'), findsOneWidget);
    });
  });

  group('Alur transaksi dengan Provider', () {
    testWidgets('tambah, edit, hapus item dan lanjut ke pembayaran', (
      tester,
    ) async {
      final provider = TransactionProvider()..pilihPelanggan(_nadia);

      await _pump(
        tester,
        _denganProvider(
          MaterialApp(home: TransactionScreen(pelanggan: _nadia)),
          transactionProvider: provider,
        ),
      );

      expect(find.text('Belum ada layanan'), findsOneWidget);
      expect(find.text('Rp0'), findsOneWidget);

      final lanjutButton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Lanjut Pembayaran'),
      );
      expect(lanjutButton.onPressed, isNull);

      // Item 1: Cuci Setrika Reguler 3,5 kg.
      await tester.tap(find.text('Tambah Layanan'));
      await tester.pumpAndSettle();
      expect(find.byType(AddServiceScreen), findsOneWidget);

      final tambah = find.widgetWithIcon(IconButton, Icons.add);
      for (var i = 0; i < 5; i++) {
        await tester.tap(tambah);
        await tester.pump();
      }

      await tester.enterText(find.byType(TextField), 'Pisahkan pakaian putih');
      await tester.tap(find.text('Tambahkan Item'));
      await tester.pumpAndSettle();

      expect(provider.jumlahItem, 1);
      expect(provider.subtotal, 28000);
      expect(find.text('Belum ada layanan'), findsNothing);
      expect(find.text('3,5 kg × Rp8.000'), findsOneWidget);
      expect(find.text('Pisahkan pakaian putih'), findsOneWidget);

      // Item 2: Setrika Saja Reguler 3 kg.
      await tester.tap(find.text('Tambah Layanan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Setrika Saja'));
      await tester.pumpAndSettle();

      for (var i = 0; i < 4; i++) {
        await tester.tap(tambah);
        await tester.pump();
      }

      await tester.ensureVisible(find.text('Tambahkan Item'));
      await tester.tap(find.text('Tambahkan Item'));
      await tester.pumpAndSettle();

      expect(provider.jumlahItem, 2);
      expect(provider.subtotal, 43000);
      expect(find.text('3 kg × Rp5.000'), findsOneWidget);
      expect(find.text('Rp43.000'), findsOneWidget);

      // Edit item pertama: 3,5 kg -> 4 kg.
      await tester.tap(find.byIcon(Icons.edit_outlined).first);
      await tester.pumpAndSettle();

      expect(find.text('Edit Layanan'), findsOneWidget);
      expect(find.text('4,0'), findsNothing);

      await tester.tap(find.widgetWithIcon(IconButton, Icons.add));
      await tester.pump();
      expect(find.text('4,0'), findsOneWidget);

      await tester.ensureVisible(find.text('Simpan Perubahan'));
      await tester.tap(find.text('Simpan Perubahan'));
      await tester.pumpAndSettle();

      expect(provider.jumlahItem, 2);
      expect(provider.subtotal, 47000);
      expect(find.text('4 kg × Rp8.000'), findsOneWidget);
      expect(find.text('Rp47.000'), findsOneWidget);

      // Hapus item kedua: batal lalu konfirmasi.
      final hapusKedua = find.byIcon(Icons.delete_outline).last;
      await tester.ensureVisible(hapusKedua);
      await tester.tap(hapusKedua);
      await tester.pumpAndSettle();

      expect(find.text('Hapus Item'), findsOneWidget);
      expect(find.text('Hapus layanan Setrika Saja?'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, 'Batal'));
      await tester.pumpAndSettle();
      expect(provider.jumlahItem, 2);

      await tester.tap(find.byIcon(Icons.delete_outline).last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, 'Hapus'));
      await tester.pumpAndSettle();

      expect(provider.jumlahItem, 1);
      expect(provider.subtotal, 32000);
      expect(find.text('Setrika Saja'), findsNothing);

      // Catatan transaksi dan estimasi selesai.
      await tester.enterText(find.byType(TextFormField), 'Ambil sore');
      await tester.pump();
      expect(provider.catatan, 'Ambil sore');

      final estimasi = DateTime(2026, 12, 20, 17);
      provider.ubahEstimasi(estimasi);
      await tester.pump();
      expect(find.text('20/12/2026, 17:00'), findsOneWidget);

      // Lanjut ke halaman pembayaran yang membaca Provider yang sama.
      await tester.tap(find.text('Lanjut Pembayaran'));
      await tester.pumpAndSettle();

      expect(find.byType(PaymentScreen), findsOneWidget);
      expect(find.text('Nadia Putri'), findsOneWidget);
      expect(find.text('Total Tagihan'), findsOneWidget);
      expect(find.text('Rp32.000'), findsWidgets);
      expect(find.text('Jenis Pembayaran'), findsOneWidget);
      expect(find.text('Metode Pembayaran'), findsOneWidget);
    });

    testWidgets('transaksi baru mereset draft transaksi lama', (tester) async {
      final provider = TransactionProvider()
        ..pilihPelanggan(_nadia)
        ..tambahItem(
          _buatItem(id: 'LAMA', layanan: daftarLayanan.first, jumlah: 2),
        );

      expect(provider.subtotal, 16000);

      await _pump(
        tester,
        _denganProvider(
          const MaterialApp(home: DashboardScreen(role: 'Staff')),
          transactionProvider: provider,
        ),
      );

      await tester.ensureVisible(find.text('Transaksi Baru'));
      await tester.tap(find.text('Transaksi Baru'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nadia Putri'));
      await tester.pumpAndSettle();

      expect(find.byType(TransactionScreen), findsOneWidget);
      expect(provider.items, isEmpty);
      expect(provider.subtotal, 0);
      expect(provider.pelanggan?.nama, 'Nadia Putri');
      expect(find.text('Belum ada layanan'), findsOneWidget);
    });
  });

  group('Pembayaran (Latihan 3)', () {
    testWidgets('menghitung total, DP, kembalian, sisa, dan status', (
      tester,
    ) async {
      await _pump(tester, const MaterialApp(home: PaymentSimulationScreen()));

      expect(find.text('Rp43.000'), findsOneWidget);
      expect(find.text('Rp40.000'), findsOneWidget);
      expect(find.text('Rp10.000'), findsNWidgets(2));
      expect(find.text('Rp30.000'), findsOneWidget);
      expect(find.text('DP'), findsNWidgets(2));

      // Metode Lunas: nominal = total tagihan.
      await tester.tap(find.text('Lunas').first);
      await tester.pumpAndSettle();

      expect(
        find.text('Uang diterima kurang dari nominal pembayaran.'),
        findsOneWidget,
      );
      expect(find.text('Rp0'), findsNWidgets(2));

      await tester.enterText(find.byType(TextField).at(1), '50000');
      await tester.pump();

      expect(
        find.text('Uang diterima kurang dari nominal pembayaran.'),
        findsNothing,
      );
      expect(find.text('Rp10.000'), findsOneWidget);
      expect(find.text('Rp0'), findsOneWidget);

      // Metode Bayar Nanti.
      await tester.tap(find.text('Bayar Nanti').first);
      await tester.pumpAndSettle();

      expect(find.text('Belum Dibayar'), findsOneWidget);
      expect(find.text('Rp0'), findsNWidgets(2));
      expect(find.text('Rp40.000'), findsNWidgets(2));

      // Diskon melebihi subtotal.
      await tester.enterText(find.byType(TextField).first, '50000');
      await tester.pump();

      expect(
        find.text('Diskon tidak boleh melebihi subtotal.'),
        findsOneWidget,
      );
      expect(find.text('Rp0'), findsNWidgets(4));
    });
  });
}
