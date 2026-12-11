import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry/widgets/customer_card.dart';

void main() {
  testWidgets('CustomerCard menampilkan nama dan nomor WhatsApp', (
    tester,
  ) async {
    var diklik = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomerCard(
            nama: 'Nadia Putri',
            nomorWhatsApp: '0812 0000 1234',
            alamat: 'Jl. Melati No. 5',
            onTap: () => diklik = true,
          ),
        ),
      ),
    );

    expect(find.text('Nadia Putri'), findsOneWidget);
    expect(find.text('0812 0000 1234'), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);

    // Alamat tetap tersimpan di data walau tidak dicetak di kartu.
    final card = tester.widget<CustomerCard>(find.byType(CustomerCard));
    expect(card.alamat, 'Jl. Melati No. 5');

    await tester.tap(find.byType(CustomerCard));
    expect(diklik, isTrue);
  });
}
