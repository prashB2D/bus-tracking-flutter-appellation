
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  static const String _tokenKey = "auth_token";
  static const String _userDataKey = "auth_user_data";

  // Base URL with IP address (NOT localhost)
  static const String baseUrl = 'http://192.168.31.41:8080';

  // Endpoints
  static const String _loginEndpoint = '/api/auth/login';

  /// 🔐 Store token
  static Future<void> storeToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  /// 🔐 Store user data
  static Future<void> storeUserData(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userDataKey, jsonEncode(user.toJson()));
  }

  /// 🔐 Login request
static Future<Map<String, dynamic>> login(String userId, String password) async {
  try {
    final url = '$baseUrl$_loginEndpoint';
    print('Login attempt → userId=$userId, password=$password');
    print('URL: $url');

    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: json.encode({
        'userId': userId,
        'password': password,
      }),
    );

    print('Response Status: ${response.statusCode}');
    print('Response Body: ${response.body}');

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      // Create User object using the fromJson factory
      final user = User.fromJson(data);

      // Store token and user data locally
      await storeToken(data['token']);
      await storeUserData(user);

      return {
        'success': true,
        'data': data,
        'role': data['role'],
        'token': data['token'],
        'userId': data['userId'],
        'user': user,  // Add the user object to the result
      };
    } else {
      return {
        'success': false,
        'error': 'Login failed: ${response.statusCode} - ${response.body}'
      };
    }
  } catch (e) {
    print('Login exception: $e');
    return {'success': false, 'error': 'Exception: $e'};
  }
}

  /// 🔐 Logout
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userDataKey);
  }

  /// 🔐 Check if logged in
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    return token != null && token.isNotEmpty;
  }

  /// 🔐 Get stored token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// 🔐 Get current user from storage
  static Future<User?> getCurrentUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString(_userDataKey);
      if (userData != null) {
        return User.fromJson(jsonDecode(userData));
      }
      return null;
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }

  /// 🔐 Get User ID
  static Future<String?> getUserId() async {
    final user = await getCurrentUser();
    return user?.id;
  }

  /// 🔐 Get User Role
  static Future<String?> getRole() async {
    final user = await getCurrentUser();
    return user?.role;
  }
}
