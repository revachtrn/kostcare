import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/app_theme.dart';
import 'providers/app_providers.dart';
import 'screens/splash/splash_screen.dart';

void main() => runApp(const KostCareApp());

/// Dipakai untuk menampilkan pemberitahuan dari mana saja.
final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

void _notify(String message) {
  messengerKey.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
}

class KostCareApp extends StatelessWidget {
  const KostCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    const transitions = PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
      },
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NavProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider(onNotify: _notify)),
        ChangeNotifierProvider(create: (_) => OrderProvider(onNotify: _notify)),
      ],
      child: MaterialApp(
        title: 'KostCare',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: messengerKey,
        theme: AppTheme.light().copyWith(pageTransitionsTheme: transitions),
        // Bahasa Indonesia (kalender, tombol, dan teks bawaan Flutter).
        locale: const Locale('id', 'ID'),
        supportedLocales: const [Locale('id', 'ID'), Locale('en', 'US')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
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