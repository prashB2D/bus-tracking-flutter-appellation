
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/bus.dart';
import 'auth_service.dart';

class BusService {
  // Base URL with IP address
  static const String baseUrl = 'http://192.168.31.41:8080';

  // Endpoint paths
  static const String _busesEndpoint = '/api/buses';

  /// 🔹 Get all buses
  static Future<List<Bus>> getBuses() async {
    try {
      final token = await AuthService.getToken();
      if (token == null) throw Exception('No authentication token found');

      final response = await http.get(
        Uri.parse('$baseUrl$_busesEndpoint'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Bus.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load buses: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  /// 🔹 Create a new bus
  static Future<Bus> createBus(String busNumber, String color) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) throw Exception('No authentication token found');

      final response = await http.post(
        Uri.parse('$baseUrl$_busesEndpoint'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'busNumber': busNumber,
          'color': color,
        }),
      );

      if (response.statusCode == 200) {
        return Bus.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to create bus: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  /// 🔹 Delete a bus by ID
  static Future<void> deleteBus(int busId) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) throw Exception('No authentication token found');

      final response = await http.delete(
        Uri.parse('$baseUrl$_busesEndpoint/$busId'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete bus: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
