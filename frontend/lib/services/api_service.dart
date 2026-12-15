import 'package:http/http.dart' as http;
import 'dart:convert';

class ApiService {
  static const String baseUrl = 'http://192.168.1.29:8000/api';
  static String? _token;

  // Set token from storage (e.g., SharedPreferences)
  static void setToken(String token) {
    _token = token;
  }

  // Get current token
  static String? get token => _token;

  // Login with email and password
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      _token = data['token']?.toString() ?? '';
      return data;
    }

    throw Exception('Login failed: ${response.reasonPhrase}');
  }

  // Register with name, email, and password
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': password,
      }),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      _token = data['token']?.toString() ?? '';
      return data;
    }

    throw Exception('Register failed: ${response.reasonPhrase}');
  }

  // Login with Google
  static Future<Map<String, dynamic>> loginWithGoogle({
    required String name,
    required String email,
  }) async {
    // For Google login, we use a simplified approach
    // The backend may handle Google authentication differently
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'email': email,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      _token = data['token']?.toString() ?? '';
      return data;
    }

    throw Exception('Google login failed: ${response.reasonPhrase}');
  }

  // Clear token (logout)
  static void logout() {
    _token = null;
  }

  // Fetch orders dari API user yang login
  static Future<http.Response?> getOrders() async {
    final response = await http.get(
      Uri.parse('$baseUrl/orders'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_token',
      },
    );
    return response;
  }
}