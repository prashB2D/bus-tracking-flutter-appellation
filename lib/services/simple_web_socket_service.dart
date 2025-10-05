import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/io.dart';
import 'auth_service.dart';
import '../config/app_config.dart';

class SimpleWebSocketService {
  static WebSocketChannel? _channel;
  static final StreamController<Map<String, dynamic>> _messageController = 
      StreamController<Map<String, dynamic>>.broadcast();
  static bool _isConnected = false;
  static Timer? _reconnectTimer;
  static int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 10;

  static Stream<Map<String, dynamic>> get messageStream => _messageController.stream;
  static bool get isConnected => _isConnected;
  
  static final StreamController<bool> _connectionController = 
      StreamController<bool>.broadcast();
  static Stream<bool> get connectionStream => _connectionController.stream;

  static Future<void> connect() async {
    if (_isConnected) return;

    try {
      final token = await AuthService.getToken();
      final webSocketUrl = AppConfig.webSocketUrl;
      
      if (kDebugMode) {
        print('Connecting to WebSocket at: $webSocketUrl');
      }

      // Add token to URL for authentication
      final authWebSocketUrl = '$webSocketUrl?token=${token ?? ''}';
      
      _channel = IOWebSocketChannel.connect(authWebSocketUrl);

      _channel!.stream.listen(
        (message) {
          try {
            final data = jsonDecode(message);
            _messageController.add(data);
          } catch (e) {
            if (kDebugMode) print('Error parsing message: $e');
          }
        },
        onDone: () {
          _handleDisconnection();
        },
        onError: (error) {
          _handleError(error);
        },
      );

      _isConnected = true;
      _reconnectAttempts = 0;
      _connectionController.add(true);
      
      if (kDebugMode) {
        print('WebSocket connected successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('WebSocket connection failed: $e');
      }
      _handleConnectionFailure();
    }
  }

  static void _handleError(dynamic error) {
    if (kDebugMode) {
      print('WebSocket error: $error');
    }
    _handleDisconnection();
  }

  static void _handleDisconnection() {
    if (_isConnected) {
      _isConnected = false;
      _connectionController.add(false);
      
      if (kDebugMode) {
        print('WebSocket disconnected');
      }
      
      _scheduleReconnect();
    }
  }

  static void _handleConnectionFailure() {
    _isConnected = false;
    _connectionController.add(false);
    _scheduleReconnect();
  }

  static void _scheduleReconnect() {
    _reconnectTimer?.cancel();
    
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      if (kDebugMode) {
        print('Max reconnect attempts reached. Giving up.');
      }
      return;
    }

    _reconnectAttempts++;
    final delay = Duration(seconds: _calculateReconnectDelay());
    
    if (kDebugMode) {
      print('Scheduling reconnect in ${delay.inSeconds} seconds (attempt $_reconnectAttempts/$_maxReconnectAttempts)');
    }

    _reconnectTimer = Timer(delay, () {
      if (!_isConnected) {
        connect();
      }
    });
  }

  static int _calculateReconnectDelay() {
    return _reconnectAttempts * _reconnectAttempts;
  }

  static void sendMessage(Map<String, dynamic> message) {
    if (!_isConnected || _channel == null) {
      if (kDebugMode) {
        print('WebSocket not connected. Message not sent: $message');
      }
      return;
    }

    try {
      final jsonMessage = jsonEncode(message);
      _channel!.sink.add(jsonMessage);
      
      if (kDebugMode) {
        print('WebSocket message sent: $jsonMessage');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error sending WebSocket message: $e');
      }
    }
  }

  static void sendLocationUpdate({
    required int busId,
    required double latitude,
    required double longitude,
    required String driverId,
    double? speed,
    double? heading,
    double? accuracy,
  }) {
    final message = {
      'type': 'location_update',
      'busId': busId,
      'driverId': driverId,
      'latitude': latitude,
      'longitude': longitude,
      'speed': speed ?? 0.0,
      'heading': heading ?? 0.0,
      'accuracy': accuracy ?? 0.0,
      'timestamp': DateTime.now().toIso8601String(),
    };

    sendMessage(message);
  }

  static void disconnect() {
    _reconnectTimer?.cancel();
    _reconnectAttempts = _maxReconnectAttempts;
    
    try {
      _channel?.sink.close();
    } catch (e) {
      if (kDebugMode) {
        print('Error closing WebSocket connection: $e');
      }
    }
    
    _channel = null;
    _isConnected = false;
    _connectionController.add(false);
    
    if (kDebugMode) {
      print('WebSocket disconnected by user');
    }
  }

  static void dispose() {
    disconnect();
    _messageController.close();
    _connectionController.close();
  }
}