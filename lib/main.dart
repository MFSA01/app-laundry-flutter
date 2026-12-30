import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/customer_provider.dart';
import 'providers/service_provider.dart';
import 'providers/transaction_provider.dart';
import 'screens/auth_gate.dart';
import 'services/api_service.dart';
import 'services/customer_service.dart';
import 'services/laundry_service.dart';
import 'services/transaction_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SmartLaundryApp());
}

class SmartLaundryApp extends StatelessWidget {
  const SmartLaundryApp({super.key, this.createAuth});

  final AuthProvider Function()? createAuth;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => (createAuth?.call() ?? AuthProvider())..initialize(),
      child: const _SessionApp(),
    );
  }
}

class _SessionApp extends StatelessWidget {
  const _SessionApp();

  @override
  Widget build(BuildContext context) {
    final api = context.select<AuthProvider, ApiService?>((auth) => auth.api);
    final app = MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SmartLaundry',
      theme: AppTheme.lightTheme,
      home: const AuthGate(),
    );
    if (api == null) return app;

    // Navigator dan data sementara hanya hidup selama sesi ini.
    return MultiProvider(
      key: ObjectKey(api),
      providers: [
        Provider.value(value: api),
        Provider(create: (_) => TransactionService(apiService: api)),
        Provider(create: (_) => CustomerService(apiService: api)),
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
        ChangeNotifierProvider(
          create: (context) =>
              CustomerProvider(service: context.read<CustomerService>()),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              ServiceProvider(service: LaundryService(apiService: api)),
        ),
      ],
      child: app,
    );
  }
}
