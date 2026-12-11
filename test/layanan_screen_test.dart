import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry/screens/layanan_screen.dart';
import 'package:smart_laundry/widgets/layanan_card.dart';

void main() {
  testWidgets('Daftar layanan menampilkan semua item', (tester) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const MaterialApp(home: LayananScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Layanan Laundry'), findsOneWidget);
    expect(find.byType(LayananCard), findsNWidgets(4));

    expect(find.text('Cuci Setrika'), findsOneWidget);
    expect(find.text('Rp8.000 / kg'), findsOneWidget);
    expect(find.text('Cuci Kering'), findsOneWidget);
    expect(find.text('Rp6.000 / kg'), findsOneWidget);
    expect(find.text('Setrika Saja'), findsOneWidget);
    expect(find.text('Rp5.000 / kg'), findsOneWidget);
    expect(find.text('Bedcover'), findsOneWidget);
    expect(find.text('Rp25.000 / pcs'), findsOneWidget);
  });
}
