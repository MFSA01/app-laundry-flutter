import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:smart_laundry/main.dart';
import 'package:smart_laundry/providers/auth_provider.dart';
import 'package:smart_laundry/services/storage_service.dart';

class _TestStorage extends StorageService {
  String? token;

  @override
  Future<String?> getToken() async => token;

  @override
  Future<void> saveToken(String value) async => token = value;

  @override
  Future<void> deleteToken() async => token = null;

  @override
  Future<void> setLocked(bool value) async {}

  @override
  Future<bool> supportsBiometrics() async => false;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Owner masuk melalui REST API lalu keluar', (tester) async {
    final auth = AuthProvider(storage: _TestStorage());
    await tester.pumpWidget(SmartLaundryApp(createAuth: () => auth));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, 'owner@laundry.com');
    await tester.enterText(fields.last, 'Owner123!');
    final masuk = find.widgetWithText(FilledButton, 'Masuk');
    await tester.ensureVisible(masuk);
    await tester.tap(masuk);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    expect(find.text('Halo, Owner Laundry'), findsOneWidget);
    expect(find.text('Keuangan'), findsOneWidget);
    expect(await auth.logout(), isTrue);
    await tester.pumpAndSettle();
    expect(masuk, findsOneWidget);
  });
}
