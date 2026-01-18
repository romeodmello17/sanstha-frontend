import 'package:flutter/material.dart';
import 'package:sanstha_app/screens/registration_screen.dart';
import 'package:sanstha_app/services/auth_service.dart';
import 'home_screen.dart';
import 'otp_screen.dart';

const saffron = Color(0xFFFF9800);
const creamBg = Color(0xFFFFF8ED);
const softYellow = Color(0xFFFFE9B5);
const maroon = Color(0xFF8B1E1E);

const bool TEST_MODE = true;

class mobile_login_screen extends StatefulWidget {
  const mobile_login_screen({super.key});

  @override
  State<mobile_login_screen> createState() => _mobile_login_screenState();
}

class _mobile_login_screenState extends State<mobile_login_screen> {
  final TextEditingController _mobileController = TextEditingController();
  bool loading = false;

  void sendOtp() async {
    final mobile = _mobileController.text.trim();

    if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(mobile)) {
      showMsg("कृपया वैध १० अंकी मोबाईल नंबर टाका");
      return;
    }

    setState(() => loading = true);

    final exists = await AuthService.checkMobileExists(mobile);

    if (!exists) {
      setState(() => loading = false);
      showMsg("हा नंबर नोंदणीकृत नाही ❌");
      return;
    }

    if (TEST_MODE) {
      setState(() => loading = false);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
      return;
    }

    bool success = await AuthService.sendOtp(mobile);

    setState(() => loading = false);

    if (success) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OtpScreen(mobile: mobile),
        ),
      );
    } else {
      showMsg("OTP Failed");
    }
  }

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: maroon),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: creamBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 40),

              // 🌸 Logo
              Image.asset(
                "assets/images/lv.png",
                height: 100,
              ),

              const SizedBox(height: 16),

              const Text(
                "स्वानंद अध्यात्म ज्ञानपीठ",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: maroon,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "भक्त लॉगिन",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 40),

              // 📱 Mobile Field + Send OTP Button
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _mobileController,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      decoration: InputDecoration(
                        labelText: "मोबाईल नंबर",
                        prefixIcon: const Icon(Icons.phone_android),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        counterText: "",
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 56,
                    child: ElevatedButton(
                      onPressed: loading ? null : sendOtp,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: saffron,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: loading
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : const Icon(Icons.send, color: Colors.white),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RegistrationScreen()),
                  );
                },
                child: const Text(
                  "नवीन नोंदणी करा",
                  style: TextStyle(
                    color: Color(0xFF8B1E1E),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              const Text(
                "Version 2.0.0",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
