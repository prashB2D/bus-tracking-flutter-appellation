
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class ApiClient {
  static const String baseUrl = 'http://192.168.31.41:8080';

  // GET request
  static Future<http.Response> get(String url) async {
    final token = await AuthService.getToken();
    return http.get(
      Uri.parse('$baseUrl$url'),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );
  }

  // POST request
  static Future<http.Response> post(String url, Map<String, dynamic> body) async {
    final token = await AuthService.getToken();
    return http.post(
      Uri.parse('$baseUrl$url'),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );
  }

  // PUT request
  static Future<http.Response> put(String url, Map<String, dynamic> body) async {
    final token = await AuthService.getToken();
    return http.put(
      Uri.parse('$baseUrl$url'),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode(body),
    );
  }

  // DELETE request
  static Future<http.Response> delete(String url) async {
    final token = await AuthService.getToken();
    return http.delete(
      Uri.parse('$baseUrl$url'),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );
  }
}
