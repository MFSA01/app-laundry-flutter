import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'screens/welcome_screen.dart';

void main() {
  runApp(const SmartLaundryApp());
}

class SmartLaundryApp extends StatelessWidget {
  const SmartLaundryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SmartLaundry',
      theme: AppTheme.lightTheme,
      home: const WelcomeScreen(),
    );
  }
}
