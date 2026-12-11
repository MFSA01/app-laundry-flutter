import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_laundry/main.dart';
import 'package:smart_laundry/screens/dashboard_screen.dart';
import 'package:smart_laundry/screens/login_screen_class.dart';

Future<void> _pumpApp(WidgetTester tester, Widget home) async {
  await tester.binding.setSurfaceSize(const Size(420, 1200));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(home: home));
  await tester.pumpAndSettle();
}

Future<void> _login(
  WidgetTester tester,
  String email,
  String password,
) async {
  await tester.enterText(find.byType(TextFormField).first, email);
  await tester.enterText(find.byType(TextFormField).last, password);
  await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Welcome screen tampil sebagai halaman awal', (tester) async {
    await tester.pumpWidget(const SmartLaundryApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome Screen'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(2));
  });

  testWidgets('Login menolak kredensial yang salah', (tester) async {
    await _pumpApp(tester, const LoginScreen());
    await _login(tester, 'a@b.com', 'salah');

    expect(find.text('Email atau kata sandi salah.'), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);
  });

  testWidgets('Login owner membuka dashboard Owner', (tester) async {
    await _pumpApp(tester, const LoginScreen());
    await _login(tester, 'stevi@gmail.com', '12345');

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('Halo, Owner'), findsOneWidget);
    expect(find.text('Ringkasan Hari Ini'), findsOneWidget);
  });

  testWidgets('Login staff membuka dashboard Staff', (tester) async {
    await _pumpApp(tester, const LoginScreen());
    await _login(tester, 'siti@gmail.com', '12345');

    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text('Halo, Siti'), findsOneWidget);
    expect(find.text('Deadline Hari Ini'), findsOneWidget);
  });

  testWidgets('Tab Profil menampilkan informasi akun', (tester) async {
    await _pumpApp(tester, const DashboardScreen(role: 'Staff'));

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    expect(find.text('Informasi Akun'), findsOneWidget);
    expect(find.text('Siti Amelia'), findsNWidgets(2));
    expect(find.text('SmartLaundry Pusat'), findsOneWidget);
  });

  testWidgets('Tombol keluar meminta konfirmasi', (tester) async {
    await _pumpApp(tester, const DashboardScreen(role: 'Staff'));

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Keluar dari Akun'));
    await tester.tap(find.text('Keluar dari Akun'));
    await tester.pumpAndSettle();

    expect(find.text('Keluar dari akun?'), findsOneWidget);
    expect(find.text('Batal'), findsOneWidget);
  });
}
