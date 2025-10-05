import 'package:flutter/foundation.dart';

class AppConfig {
  // Replace these with your actual server URLs
  static const String productionBaseUrl = "https://your-production-server.com";
  static const String stagingBaseUrl = "https://your-staging-server.com";

  /// Base URL for REST API
  static String get baseUrl {
    if (kReleaseMode) {
      return productionBaseUrl;
    } else {
      return stagingBaseUrl;
    }
  }

  /// WebSocket URL
  static String get webSocketUrl {
    if (kReleaseMode) {
      return "wss://your-production-server.com/ws";
    } else {
      return "wss://your-staging-server.com/ws";
    }
  }

  // ===================== AUTH =====================
  static String get authLogin => "$baseUrl/api/auth/login";
  static String get authRegister => "$baseUrl/api/auth/register";
  static String get authLogout => "$baseUrl/api/auth/logout";
  static String get authMe => "$baseUrl/api/auth/me";

  // ===================== BUSES ====================
  static String get buses => "$baseUrl/api/buses";
  static String busById(int id) => "$buses/$id";

  // ===================== STOPS ====================
  static String get stops => "$baseUrl/api/stops";
  static String stopById(int id) => "$stops/$id";

  // ===================== USERS ====================
  static String get users => "$baseUrl/api/users";
  static String userById(String id) => "$users/$id";
  static String get drivers => "$users/drivers";
  static String get students => "$users/students";
}