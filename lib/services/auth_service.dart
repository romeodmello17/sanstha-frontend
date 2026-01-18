import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // for android emulator
  static const String baseUrl = "http://10.0.2.2:8080/api/auth";


  // for real device
  // http://YOUR-PC-IP:8080/api/auth
  static const String baseUrl1 = "http://192.168.92.1:8080/api/auth";



  // sent Otp
  static Future<bool> sendOtp(String mobile) async {
    final response = await http.post(
      Uri.parse("$baseUrl/send-otp"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"mobile": mobile}),
    );
    return response.statusCode == 200;
  }

  // verify Otp
  static Future<bool> verifyOtp(String mobile, String otp) async {
    final response = await http.post(
      Uri.parse("$baseUrl/verify-otp"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"mobile": mobile, "otp": otp}),
    );

    return response.body.contains("OTP Verified");
  }

  // check mobile
  static Future<bool> checkMobileExists(String mobile) async {
    final response = await http.get(
      Uri.parse("$baseUrl/check-mobile/$mobile"),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["exists"] == true;
    }

    return false;
  }


}
