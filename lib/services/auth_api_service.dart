import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthApiService {
  static const String baseUrl =
      'https://yourchoices.shop/api/v1';

  static Future<Map<String, dynamic>> _post(
    String endpoint,
    Map<String, dynamic> payload,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/$endpoint'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(payload),
    );

    final body = jsonDecode(response.body);

    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw Exception(
        body['message'] ?? 'Request failed',
      );
    }

    if (body is! Map<String, dynamic>) {
      throw Exception('Invalid server response');
    }

    return body;
  }

  static Future<Map<String, dynamic>> login(
    Map<String, dynamic> payload,
  ) async {
    final result = await _post('login', payload);
    await _saveToken(result);
    return result;
  }

  static Future<Map<String, dynamic>> register(
    Map<String, dynamic> payload,
  ) async {
    final result = await _post('register', payload);
    await _saveToken(result);
    return result;
  }

  static Future<void> _saveToken(
    Map<String, dynamic> result,
  ) async {
    final data = result['data'] is Map
        ? result['data'] as Map
        : result;

    final token = data['token'] ??
        data['access_token'];

    if (token != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', token.toString());
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token != null) {
      await http.post(
        Uri.parse('$baseUrl/logout'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
    }

    await prefs.remove('auth_token');
  }
}
