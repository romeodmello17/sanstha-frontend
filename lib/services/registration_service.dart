import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class RegistrationService {
  static const String baseUrl = "http://10.0.2.2:8080/api/auth";
  // static const String baseUrl = "http://192.168.7.2:8080/api/auth";


  // Register user
  static Future<bool> registerUser(Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse("$baseUrl/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );

    return response.statusCode == 200;
  }

  // Check if user already registered
  static Future<bool> isRegistered() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool("isRegistered") ?? false;
  }

  static Future<bool> uploadPhoto(File photo, String mobile) async {
    var request = http.MultipartRequest(
      "POST",
      Uri.parse("$baseUrl/upload-photo"),
    );

    request.fields["mobile"] = mobile;

    request.files.add(
      await http.MultipartFile.fromPath("photo", photo.path),
    );

    final response = await request.send();
    return response.statusCode == 200;
  }

}

