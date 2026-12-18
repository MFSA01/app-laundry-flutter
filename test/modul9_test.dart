import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_laundry/models/layanan.dart';
import 'package:smart_laundry/models/pelanggan.dart';
import 'package:smart_laundry/providers/customer_provider.dart';
import 'package:smart_laundry/providers/service_provider.dart';
import 'package:smart_laundry/providers/transaction_provider.dart';
import 'package:smart_laundry/screens/add_customer_screen.dart';
import 'package:smart_laundry/screens/customer_screen.dart';
import 'package:smart_laundry/screens/dashboard_screen.dart';
import 'package:smart_laundry/screens/profile_screen.dart';
import 'package:smart_laundry/screens/transaction_screen.dart';

import 'support/fake_services.dart';

List<Pelanggan> _buatDaftarPelanggan() {
  return [
    const Pelanggan(
      id: 'P001',
      nama: 'Nadia Putri',
      nomorWhatsApp: '081200001234',
      alamat: 'Jl. Melati No. 10',
    ),
    const Pelanggan(
      id: 'P002',
      nama: 'Budi Santoso',
      nomorWhatsApp: '081322224567',
      alamat: 'Jl. Kenanga No. 5',
    ),
    const Pelanggan(
      id: 'P003',
      nama: 'Siti Amelia',
      nomorWhatsApp: '081377778888',
      alamat: 'Jl. Mawar No. 8',
    ),
    const Pelanggan(
      id: 'P004',
      nama: 'Andi Wijaya',
      nomorWhatsApp: '081211112222',
      alamat: 'Jl. Anggrek No. 3',
    ),
    const Pelanggan(
      id: 'P005',
      nama: 'Rina Kartika',
      nomorWhatsApp: '081233334444',
      alamat: 'Jl. Melati No. 21',
    ),
    const Pelanggan(
      id: 'P006',
      nama: 'Dedi Kurniawan',
      nomorWhatsApp: '081355556666',
      alamat: 'Jl. Kenanga No. 17',
    ),
    const Pelanggan(
      id: 'P007',
      nama: 'Maya Sari',
      nomorWhatsApp: '081266667777',
      alamat: 'Jl. Dahlia No. 9',
    ),
    const Pelanggan(
      id: 'P008',
      nama: 'Rudi Hartono',
      nomorWhatsApp: '081388889999',
      alamat: 'Jl. Anggrek No. 14',
    ),
    const Pelanggan(
      id: 'P009',
      nama: 'Lestari Wulandari',
      nomorWhatsApp: '081344445555',
      alamat: 'Jl. Mawar No. 2',
    ),
    const Pelanggan(
      id: 'P010',
      nama: 'Agus Setiawan',
      nomorWhatsApp: '081277778888',
      alamat: 'Jl. Flamboyan No. 6',
    ),
    const Pelanggan(id: 'UMUM', nama: 'Pelanggan Umum', nomorWhatsApp: ''),
  ];
}

Widget _bungkusProvider(
  Widget child, {
  CustomerProvider? customerProvider,
  ServiceProvider? serviceProvider,
  TransactionProvider? transactionProvider,
}) {
  return MultiProvider(
    providers: [
      if (customerProvider != null)
        ChangeNotifierProvider<CustomerProvider>.value(value: customerProvider),
      if (serviceProvider != null)
        ChangeNotifierProvider<ServiceProvider>.value(value: serviceProvider),
      if (transactionProvider != null)
        ChangeNotifierProvider<TransactionProvider>.value(
          value: transactionProvider,
        ),
    ],
    child: child,
  );
}

CustomerProvider _customerProvider([List<Pelanggan>? data]) {
  return CustomerProvider(
    service: FakeCustomerService(data ?? _buatDaftarPelanggan()),
  );
}

ServiceProvider _serviceProvider() {
  return ServiceProvider(service: FakeLaundryService(daftarLayanan));
}

Future<void> _pumpDenganUkuran(
  WidgetTester tester,
  Widget widget, {
  Size size = const Size(420, 1400),
}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(widget);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Pencarian pelanggan berdasarkan nama, nomor, dan alamat', (
    tester,
  ) async {
    await _pumpDenganUkuran(
      tester,
      _bungkusProvider(
        const MaterialApp(home: CustomerScreen()),
        customerProvider: _customerProvider(),
      ),
    );

    final kolomCari = find.byType(TextField);

    // Nama tanpa membedakan huruf besar/kecil.
    await tester.enterText(kolomCari, 'NADIA');
    await tester.pumpAndSettle();
    expect(find.text('Nadia Putri'), findsOneWidget);
    expect(find.text('Budi Santoso'), findsNothing);

    // Nomor WhatsApp.
    await tester.enterText(kolomCari, '081266667777');
    await tester.pumpAndSettle();
    expect(find.text('Maya Sari'), findsOneWidget);
    expect(find.text('Nadia Putri'), findsNothing);

    // Alamat tanpa membedakan huruf besar/kecil.
    await tester.enterText(kolomCari, 'KENANGA');
    await tester.pumpAndSettle();
    expect(find.text('Budi Santoso'), findsOneWidget);
    expect(find.text('Dedi Kurniawan'), findsOneWidget);
    expect(find.text('Nadia Putri'), findsNothing);

    // Hasil kosong menampilkan icon dan pesan.
    await tester.enterText(kolomCari, 'tidak-ada');
    await tester.pumpAndSettle();
    expect(find.text('Pelanggan tidak ditemukan'), findsOneWidget);
    expect(find.byIcon(Icons.person_search_outlined), findsOneWidget);
  });

  testWidgets('Dashboard Owner membuka Pilih Pelanggan lalu Transaksi Baru', (
    tester,
  ) async {
    await _pumpDenganUkuran(
      tester,
      _bungkusProvider(
        const MaterialApp(home: DashboardScreen(role: 'Owner')),
        customerProvider: _customerProvider(),
        serviceProvider: _serviceProvider(),
        transactionProvider: TransactionProvider(),
      ),
    );

    await tester.ensureVisible(find.text('Transaksi Baru'));
    await tester.tap(find.text('Transaksi Baru'));
    await tester.pumpAndSettle();

    expect(find.text('Pilih Pelanggan'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'nadia');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nadia Putri'));
    await tester.pumpAndSettle();

    expect(find.byType(TransactionScreen), findsOneWidget);
    expect(find.text('Transaksi Baru'), findsWidgets);
    expect(find.text('Nadia Putri'), findsOneWidget);
    expect(find.text('Item Laundry'), findsOneWidget);
    expect(find.text('Belum ada layanan'), findsOneWidget);
    expect(find.text('Rp0'), findsOneWidget);
  });

  testWidgets('Dashboard Staff membuka Pilih Pelanggan lewat Transaksi Baru', (
    tester,
  ) async {
    await _pumpDenganUkuran(
      tester,
      _bungkusProvider(
        const MaterialApp(home: DashboardScreen(role: 'Staff')),
        customerProvider: _customerProvider(),
        serviceProvider: _serviceProvider(),
        transactionProvider: TransactionProvider(),
      ),
    );

    await tester.ensureVisible(find.text('Transaksi Baru'));
    await tester.tap(find.text('Transaksi Baru'));
    await tester.pumpAndSettle();

    expect(find.text('Pilih Pelanggan'), findsWidgets);
    expect(find.text('Nadia Putri'), findsOneWidget);
  });

  testWidgets('Tambah pelanggan memvalidasi input lalu mengembalikan data', (
    tester,
  ) async {
    final daftar = _buatDaftarPelanggan();
    final customerProvider = CustomerProvider(
      service: FakeCustomerService(daftar),
    );
    Pelanggan? hasil;

    await _pumpDenganUkuran(
      tester,
      _bungkusProvider(
        MaterialApp(
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      hasil = await Navigator.push<Pelanggan>(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CustomerScreen(),
                        ),
                      );
                    },
                    child: const Text('Buka Pelanggan'),
                  ),
                ),
              );
            },
          ),
        ),
        customerProvider: customerProvider,
      ),
    );

    await tester.tap(find.text('Buka Pelanggan'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tambah Pelanggan'));
    await tester.pumpAndSettle();

    expect(find.byType(AddCustomerScreen), findsOneWidget);

    // Input tidak valid.
    await tester.enterText(find.byType(TextFormField).at(0), 'S');
    await tester.enterText(find.byType(TextFormField).at(1), '08');
    await tester.tap(find.text('Gunakan Pelanggan'));
    await tester.pumpAndSettle();

    expect(find.text('Nama minimal 3 karakter'), findsOneWidget);
    expect(find.text('Nomor harus 10–15 digit'), findsOneWidget);
    expect(find.byType(AddCustomerScreen), findsOneWidget);

    // Input valid.
    await tester.enterText(find.byType(TextFormField).at(0), 'Rani Permata');
    await tester.enterText(find.byType(TextFormField).at(1), '081298765432');
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'Jl. Flamboyan No. 1',
    );
    await tester.tap(find.text('Gunakan Pelanggan'));
    await tester.pumpAndSettle();

    expect(hasil, isNotNull);
    expect(hasil!.nama, 'Rani Permata');
    expect(hasil!.nomorWhatsApp, '081298765432');
    expect(hasil!.alamat, 'Jl. Flamboyan No. 1');
    expect(
      customerProvider.pelanggan.any((item) => item.nama == 'Rani Permata'),
      isTrue,
    );
    expect(find.byType(CustomerScreen), findsNothing);
  });

  testWidgets('Form tambah pelanggan meminta konfirmasi saat dibatalkan', (
    tester,
  ) async {
    await _pumpDenganUkuran(
      tester,
      MaterialApp(
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push<void>(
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
    );

    await tester.tap(find.text('Buka Form'));
    await tester.pumpAndSettle();
    expect(find.byType(AddCustomerScreen), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'Nadia');
    await tester.pump();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('Batalkan pengisian?'), findsOneWidget);
    expect(
      find.text('Data pelanggan yang telah dimasukkan belum disimpan.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Lanjut Mengisi'));
    await tester.pumpAndSettle();
    expect(find.byType(AddCustomerScreen), findsOneWidget);

    await tester.ensureVisible(find.text('Batal'));
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Batalkan pengisian?'), findsOneWidget);

    await tester.tap(find.text('Batalkan'));
    await tester.pumpAndSettle();
    expect(find.byType(AddCustomerScreen), findsNothing);
  });

  testWidgets('Edit profil menyimpan perubahan dan menampilkan SnackBar', (
    tester,
  ) async {
    await _pumpDenganUkuran(
      tester,
      const MaterialApp(home: Scaffold(body: ProfileScreen())),
    );

    await tester.ensureVisible(find.text('Edit Profil'));
    await tester.tap(find.text('Edit Profil'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Profil'), findsWidgets);

    await tester.enterText(find.byType(TextFormField).at(0), 'Stevi Ema');
    await tester.enterText(find.byType(TextFormField).at(1), 'stevi@mail.com');
    await tester.enterText(find.byType(TextFormField).at(2), '081234567890');
    await tester.enterText(
      find.byType(TextFormField).at(3),
      'SmartLaundry Melati',
    );

    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Profil berhasil diperbarui.'), findsOneWidget);
    expect(find.text('Stevi Ema'), findsNWidgets(2));
    expect(find.text('SmartLaundry Melati'), findsOneWidget);
    expect(find.text('stevi@mail.com'), findsOneWidget);
  });
}
