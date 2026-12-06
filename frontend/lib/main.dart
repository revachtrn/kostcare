import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/app_theme.dart';
import 'providers/app_providers.dart';
import 'screens/splash/splash_screen.dart';

void main() => runApp(const KostCareApp());

class KostCareApp extends StatelessWidget {
  const KostCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NavProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
      ],
      child: MaterialApp(
        title: 'KostCare',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        // Membatasi lebar agar di Chrome terlihat seperti layar HP.
        builder: (context, child) {
          return ColoredBox(
            color: const Color(0xFFDDE5F2),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 412),
                child: ClipRect(child: child),
              ),
            ),
          );
        },
        home: const SplashScreen(),
      ),
    );
  }
}