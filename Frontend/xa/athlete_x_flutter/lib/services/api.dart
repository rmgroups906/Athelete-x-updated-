import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static String get baseUrl {
    return "http://192.168.1.14:8080"; // ✅ your backend URL
  }

  // ✅ Save token
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("auth_token", token);
  }

  // ✅ Get token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString("auth_token");
  }

  // ✅ Signup
  static Future<Map<String, dynamic>> signup(
      String name, String email, String password) async {
    final url = Uri.parse("$baseUrl/auth/signup");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name,
        "email": email,
        "password": password,
      }),
    );

    print("Signup response ${response.statusCode}: ${response.body}");

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      if (data.containsKey("access_token")) {
        await saveToken(data["access_token"]);
        print("✅ Saved token from signup: ${data["access_token"]}");
      }
      return data;
    } else {
      throw Exception("Signup failed: ${response.body}");
    }
  }

  // ✅ Login
  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    final url = Uri.parse("$baseUrl/auth/login");

    final bodyString =
        "username=${Uri.encodeQueryComponent(email)}&password=${Uri.encodeQueryComponent(password)}";

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/x-www-form-urlencoded"},
      body: bodyString,
    );

    print("Login response ${response.statusCode}: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data.containsKey("access_token")) {
        await saveToken(data["access_token"]);
        print("✅ Saved token from login: ${data["access_token"]}");
      }
      return data;
    } else {
      throw Exception("Login failed: ${response.body}");
    }
  }

  // ✅ Get profile
  static Future<Map<String, dynamic>> getProfile() async {
    final token = await getToken();
    if (token == null) throw Exception("No token found");

    final url = Uri.parse("$baseUrl/profile");
    final response = await http.get(
      url,
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to load profile: ${response.body}");
    }
  }

  // ✅ Analyze posture (AI real-time)
  static Future<Map<String, dynamic>> analyzePosture(String frameData) async {
    final token = await getToken();
    if (token == null) throw Exception("No token found");

    final url = Uri.parse("$baseUrl/ai/posture");

    final body = jsonEncode({"frameData": frameData});

    final response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: body,
    );

    print("Posture response ${response.statusCode}: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      // ✅ Ensure fields match backend schema
      return {
        "repValid": data["repValid"] ?? false,
        "corrections": data["corrections"] ?? "No feedback",
        "confidence": data["confidence"] ?? 0.0,
      };
    } else {
      throw Exception(
          "Posture analysis failed: ${response.statusCode} ${response.body}");
    }
  }

  // ✅ End workout
  static Future<Map<String, dynamic>> endWorkout(int workoutId) async {
    final token = await getToken();
    if (token == null) throw Exception("No token found");

    final response = await http.patch(
      Uri.parse("$baseUrl/workouts/$workoutId/end"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Failed to end workout: ${response.body}");
    }
  }
}
