import 'package:flutter/material.dart';
import 'package:sanstha_app/screens/mobile_login_screen.dart';
import 'package:sanstha_app/screens/splash_screen.dart';
import 'package:sanstha_app/services/token_service.dart';
import 'package:sanstha_app/utils/app_localization.dart';
import 'package:provider/provider.dart';
import 'utils/language_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => LanguageProvider(),
      child: const SansthaApp(),
    ),
  );
}

class SansthaApp extends StatelessWidget {
  const SansthaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LanguageProvider>().locale;


    return MaterialApp(
      title: "sanstha",
      locale: locale,
      theme: ThemeData(
        primaryColor: const Color(0xFFFF9800),
        scaffoldBackgroundColor: Colors.white,

        appBarTheme: AppBarTheme(
          backgroundColor: Color(0xFFFF9800),
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),

        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontSize: 16),
          titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
      ),


      home: const SplashScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final languageCode = context.watch<LanguageProvider>().locale.languageCode;

    final localization = AppLocalization(Locale(languageCode));

    return Scaffold(
      appBar: AppBar(title: Text(localization.translate("app_title"))),
      body: Center(
        child: Text(
          localization.translate("welcome"),
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
