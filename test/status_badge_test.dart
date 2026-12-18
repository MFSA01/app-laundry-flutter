import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry/widgets/status_badge.dart';
import 'package:smart_laundry/widgets/transaction_card.dart';

void main() {
  test('Warna status sesuai ketentuan', () {
    expect(StatusBadge.colorFor('Diterima'), Colors.lightBlue);
    expect(StatusBadge.colorFor('Dicuci'), Colors.blue);
    expect(StatusBadge.colorFor('Disetrika'), Colors.deepPurple);
    expect(StatusBadge.colorFor('Siap Diambil'), Colors.green);
    expect(StatusBadge.colorFor('Selesai'), Colors.grey);
  });

  testWidgets('StatusBadge menampilkan teks status', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: StatusBadge(status: 'Disetrika')),
      ),
    );

    expect(find.text('Disetrika'), findsOneWidget);

    final text = tester.widget<Text>(find.text('Disetrika'));
    expect(text.style?.color, Colors.deepPurple);
  });

  testWidgets('TransactionCard memakai warna status', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TransactionCard(
            invoice: 'INV-001',
            pelanggan: 'Nadia',
            estimasi: '17.00',
            status: 'Selesai',
          ),
        ),
      ),
    );

    final label = tester.widget<Text>(
      find.descendant(
        of: find.byType(StatusBadge),
        matching: find.text('Selesai'),
      ),
    );
    expect(label.style?.color, Colors.grey);
  });
}
