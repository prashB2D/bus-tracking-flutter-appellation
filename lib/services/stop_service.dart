
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/stop.dart';
import 'auth_service.dart';

class StopService {
  // Base URL with IP address
  static const String baseUrl = 'http://192.168.31.41:8080';

  // Endpoint paths
  static const String _stopsEndpoint = '/api/stops';

  /// 🔹 Get all stops
  static Future<List<Stop>> getStops() async {
    try {
      final token = await AuthService.getToken();
      if (token == null) throw Exception('No authentication token found');

      final response = await http.get(
        Uri.parse('$baseUrl$_stopsEndpoint'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Stop.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load stops: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  /// 🔹 Create a new stop
  static Future<Stop> createStop(String name, double lat, double lng) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) throw Exception('No authentication token found');

      final response = await http.post(
        Uri.parse('$baseUrl$_stopsEndpoint'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'name': name,
          'latitude': lat,
          'longitude': lng,
        }),
      );

      if (response.statusCode == 200) {
        return Stop.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to create stop: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  /// 🔹 Delete a stop by ID
  static Future<void> deleteStop(int stopId) async {
    try {
      final token = await AuthService.getToken();
      if (token == null) throw Exception('No authentication token found');

      final response = await http.delete(
        Uri.parse('$baseUrl$_stopsEndpoint/$stopId'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete stop: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}
