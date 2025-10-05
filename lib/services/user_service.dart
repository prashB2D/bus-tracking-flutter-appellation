
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import 'auth_service.dart';

class UserService {
  // Base URL with IP address
  static const String baseUrl = 'http://192.168.31.41:8080';

  // Endpoint paths
  static const String _driversEndpoint = '/api/users/drivers';
  static const String _studentsEndpoint = '/api/users/students';
  static const String _usersEndpoint = '/api/users';

  /// 🔹 Get all drivers
  static Future<List<User>> getDrivers() async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl$_driversEndpoint'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => User.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load drivers: ${response.statusCode} - ${response.body}');
    }
  }

  /// 🔹 Get all students
  static Future<List<User>> getStudents() async {
    final token = await AuthService.getToken();
    final response = await http.get(
      Uri.parse('$baseUrl$_studentsEndpoint'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => User.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load students: ${response.statusCode} - ${response.body}');
    }
  }

  /// 🔹 Create a driver
  static Future<User> createDriver(String userId, String password, String name) async {
    final token = await AuthService.getToken();
    final response = await http.post(
      Uri.parse('$baseUrl$_driversEndpoint'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'userId': userId,
        'password': password,
        'name': name,
      }),
    );

    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create driver: ${response.statusCode} - ${response.body}');
    }
  }

  /// 🔹 Create a student
  static Future<User> createStudent(String userId, String password, String name) async {
    final token = await AuthService.getToken();
    final response = await http.post(
      Uri.parse('$baseUrl$_studentsEndpoint'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'userId': userId,
        'password': password,
        'name': name,
      }),
    );

    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create student: ${response.statusCode} - ${response.body}');
    }
  }

  /// 🔹 Delete a user by ID
  static Future<void> deleteUser(String userId) async {
    final token = await AuthService.getToken();
    final response = await http.delete(
      Uri.parse('$baseUrl$_usersEndpoint/$userId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete user: ${response.statusCode} - ${response.body}');
    }
  }
}
