import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sanstha_app/screens/mobile_login_screen.dart';
import 'package:sanstha_app/screens/registration_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/registration_service.dart';
import '../services/token_service.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _controller.forward();

    Timer(const Duration(seconds: 3), () async {
      final prefs = await SharedPreferences.getInstance();

      final isRegistered = prefs.getBool("isRegistered") ?? false;
      final isLoggedIn = prefs.getBool("isLoggedIn") ?? false;

      if (isRegistered && isLoggedIn) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else if (isRegistered) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const mobile_login_screen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const RegistrationScreen()),
        );
      }
      print("Registered: $isRegistered");
      print("LoggedIn: $isLoggedIn");
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Guru Image
            Center(
              child: SizedBox(
                height:
                    MediaQuery.of(context).size.height * 0.6, // Max 60% height
                child: Image.asset('assets/images/bb1.png', fit: BoxFit.contain),
              ),
            ),

            const SizedBox(height: 10),

            // App Name
            const Text(
              "श्री स्वानंद अध्यात्म ज्ञानपीठ",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFF9800), // saffron
              ),
            ),

            const SizedBox(height: 6),

            // Tagline
            const Text(
              "भक्ती • सेवा • संस्कार",
              style: TextStyle(
                fontSize: 17,
                color: Colors.blueGrey,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
