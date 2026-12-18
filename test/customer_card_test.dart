import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry/models/pelanggan.dart';
import 'package:smart_laundry/widgets/customer_card.dart';

void main() {
  testWidgets('CustomerCard menampilkan nama dan nomor WhatsApp', (
    tester,
  ) async {
    var diklik = false;

    const pelanggan = Pelanggan(
      id: 'P001',
      nama: 'Nadia Putri',
      nomorWhatsApp: '081200001234',
      alamat: 'Jl. Melati No. 5',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomerCard(pelanggan: pelanggan, onTap: () => diklik = true),
        ),
      ),
    );

    expect(find.text('Nadia Putri'), findsOneWidget);
    expect(find.text('081200001234'), findsOneWidget);
    expect(find.byIcon(Icons.person), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);

    // Alamat tetap tersimpan di data walau tidak dicetak di kartu.
    final card = tester.widget<CustomerCard>(find.byType(CustomerCard));
    expect(card.pelanggan.alamat, 'Jl. Melati No. 5');

    await tester.tap(find.byType(CustomerCard));
    expect(diklik, isTrue);
  });

  testWidgets('CustomerCard menampilkan label tanpa nomor WhatsApp', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomerCard(
            pelanggan: const Pelanggan(
              id: 'UMUM',
              nama: 'Pelanggan Umum',
              nomorWhatsApp: '',
            ),
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('Pelanggan Umum'), findsOneWidget);
    expect(find.text('Tanpa nomor WhatsApp'), findsOneWidget);
  });
}
