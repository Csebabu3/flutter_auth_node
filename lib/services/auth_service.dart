import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  final storage = FlutterSecureStorage();

  // Change this depending on environment:
  // - Android Emulator: http://10.0.2.2:3000/api/auth
  // - iOS Simulator: http://localhost:3000/api/auth
  // - Real device: http://YOUR_PC_IP:3000/api/auth
  // final String baseUrl = 'http://10.0.2.2:3000/api/auth';
  final String baseUrl = 'http://localhost:3000/api/auth';

  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    final res = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );

    final body = jsonDecode(res.body);
    if (res.statusCode == 201) {
      await storage.write(key: 'token', value: body['token']);
      return body;
    } else {
      throw Exception(body['message'] ?? 'Registration failed');
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    final body = jsonDecode(res.body);
    if (res.statusCode == 200) {
      await storage.write(key: 'token', value: body['token']);
      return body;
    } else {
      throw Exception(body['message'] ?? 'Login failed');
    }
  }

  Future<Map<String, dynamic>> getProfile() async {
    final token = await storage.read(key: 'token');
    if (token == null) throw Exception('Not authenticated');

    final res = await http.get(
      Uri.parse('$baseUrl/me'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (res.statusCode == 200) return jsonDecode(res.body);
    throw Exception('Failed to fetch profile: ${res.body}');
  }

  Future<void> logout() async {
    await storage.delete(key: 'token');
  }
}
