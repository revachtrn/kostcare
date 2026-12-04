import 'package:flutter/material.dart';
import 'core/app_theme.dart';
import 'screens/splash/splash_screen.dart';

void main() {
  runApp(const KostCareApp());
}

class KostCareApp extends StatelessWidget {
  const KostCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KostCare',
      theme: AppTheme.light(),
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}