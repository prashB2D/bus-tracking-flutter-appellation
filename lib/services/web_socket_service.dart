
// import 'dart:async';
// import 'dart:convert';
// import 'package:flutter/foundation.dart';
// import 'package:web_socket_channel/web_socket_channel.dart';
// import 'package:web_socket_channel/io.dart';
// import 'auth_service.dart';

// class WebSocketService {
//   // Base WebSocket URL with IP address
//   static const String _webSocketBaseUrl = 'ws://192.168.31.41:8080/ws';

//   static WebSocketChannel? _channel;
//   static final StreamController<Map<String, dynamic>> _messageController =
//       StreamController<Map<String, dynamic>>.broadcast();
//   static bool _isConnected = false;
//   static Timer? _reconnectTimer;
//   static int _reconnectAttempts = 0;
//   static const int _maxReconnectAttempts = 10;

//   static Stream<Map<String, dynamic>> get messageStream => _messageController.stream;
//   static bool get isConnected => _isConnected;

//   static final StreamController<bool> _connectionController =
//       StreamController<bool>.broadcast();
//   static Stream<bool> get connectionStream => _connectionController.stream;

//   /// Connect to the WebSocket server
//   static Future<void> connect() async {
//     if (_isConnected) return;

//     try {
//       final token = await AuthService.getToken();
//       final authWebSocketUrl = '$_webSocketBaseUrl?token=${token ?? ''}';

//       if (kDebugMode) {
//         print('Connecting to WebSocket at: $authWebSocketUrl');
//       }

//       _channel = IOWebSocketChannel.connect(Uri.parse(authWebSocketUrl));

//       _channel!.stream.listen(
//         (message) {
//           try {
//             final data = jsonDecode(message);
//             _messageController.add(data);
//           } catch (e) {
//             if (kDebugMode) print('Error parsing message: $e');
//           }
//         },
//         onDone: () {
//           _handleDisconnection();
//         },
//         onError: (error) {
//           _handleError(error);
//         },
//       );

//       _isConnected = true;
//       _reconnectAttempts = 0;
//       _connectionController.add(true);

//       if (kDebugMode) {
//         print('WebSocket connected successfully');
//       }
//     } catch (e) {
//       if (kDebugMode) {
//         print('WebSocket connection failed: $e');
//       }
//       _handleConnectionFailure();
//     }
//   }

//   static void _handleError(dynamic error) {
//     if (kDebugMode) {
//       print('WebSocket error: $error');
//     }
//     _handleDisconnection();
//   }

//   static void _handleDisconnection() {
//     if (_isConnected) {
//       _isConnected = false;
//       _connectionController.add(false);

//       if (kDebugMode) {
//         print('WebSocket disconnected');
//       }

//       _scheduleReconnect();
//     }
//   }

//   static void _handleConnectionFailure() {
//     _isConnected = false;
//     _connectionController.add(false);
//     _scheduleReconnect();
//   }

//   static void _scheduleReconnect() {
//     _reconnectTimer?.cancel();

//     if (_reconnectAttempts >= _maxReconnectAttempts) {
//       if (kDebugMode) {
//         print('Max reconnect attempts reached. Giving up.');
//       }
//       return;
//     }

//     _reconnectAttempts++;
//     final delay = Duration(seconds: _reconnectAttempts * _reconnectAttempts);

//     if (kDebugMode) {
//       print('Scheduling reconnect in ${delay.inSeconds} seconds (attempt $_reconnectAttempts/$_maxReconnectAttempts)');
//     }

//     _reconnectTimer = Timer(delay, () {
//       if (!_isConnected) {
//         connect();
//       }
//     });
//   }

//   /// Send a raw message to the WebSocket server
//   static void sendMessage(Map<String, dynamic> message) {
//     if (!_isConnected || _channel == null) {
//       if (kDebugMode) {
//         print('WebSocket not connected. Message not sent: $message');
//       }
//       return;
//     }

//     try {
//       final jsonMessage = jsonEncode(message);
//       _channel!.sink.add(jsonMessage);

//       if (kDebugMode) {
//         print('WebSocket message sent: $jsonMessage');
//       }
//     } catch (e) {
//       if (kDebugMode) {
//         print('Error sending WebSocket message: $e');
//       }
//     }
//   }

//   /// Send location update message
//   static void sendLocationUpdate({
//     required int busId,
//     required double latitude,
//     required double longitude,
//     required String driverId,
//     double? speed,
//     double? heading,
//     double? accuracy,
//   }) {
//     final message = {
//       'type': 'location_update',
//       'busId': busId,
//       'driverId': driverId,
//       'latitude': latitude,
//       'longitude': longitude,
//       'speed': speed ?? 0.0,
//       'heading': heading ?? 0.0,
//       'accuracy': accuracy ?? 0.0,
//       'timestamp': DateTime.now().toIso8601String(),
//     };

//     sendMessage(message);
//   }

//   /// Disconnect from the WebSocket server
//   static void disconnect() {
//     _reconnectTimer?.cancel();
//     _reconnectAttempts = _maxReconnectAttempts;

//     try {
//       _channel?.sink.close();
//     } catch (e) {
//       if (kDebugMode) {
//         print('Error closing WebSocket connection: $e');
//       }
//     }

//     _channel = null;
//     _isConnected = false;
//     _connectionController.add(false);

//     if (kDebugMode) {
//       print('WebSocket disconnected by user');
//     }
//   }

//   /// Clean up resources
//   static void dispose() {
//     disconnect();
//     _messageController.close();
//     _connectionController.close();
//   }
// }
// lib/services/web_socket_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:stomp_dart_client/stomp_dart_client.dart';

// import 'package:stomp_dart_client/stomp.dart';
// import 'package:stomp_dart_client/stomp_config.dart';
// import 'package:stomp_dart_client/stomp_frame.dart';
import 'package:mark_gps5/services/auth_service.dart';

/// STOMP-based WebSocketService with backward-compatible static API
class WebSocketService {
  WebSocketService._privateConstructor();
  static final WebSocketService _instance = WebSocketService._privateConstructor();

  StompClient? _stompClient;

  static final StreamController<Map<String, dynamic>> _messageController =
      StreamController<Map<String, dynamic>>.broadcast();
  static final StreamController<bool> _connectionController =
      StreamController<bool>.broadcast();

  static Stream<Map<String, dynamic>> get messageStream => _messageController.stream;
  static Stream<bool> get connectionStream => _connectionController.stream;

  static bool _isConnected = false;
  static String _defaultWsUrl = 'ws://192.168.31.41:8080/ws';

  static Future<void> connect({String? wsUrl, String? token}) async {
    await _instance._connect(wsUrl: wsUrl, token: token);
  }

  static void disconnect() {
    _instance._disconnect();
  }

  static void sendLocationUpdate(Map<String, dynamic> data) {
    _instance._sendLocationUpdate(data);
  }

  Future<void> _connect({String? wsUrl, String? token}) async {
    if (_isConnected) return;

    final resolvedUrl = wsUrl ?? _defaultWsUrl;
    String? resolvedToken = token;

    if (resolvedToken == null) {
      try {
        resolvedToken = await AuthService.getToken();
      } catch (_) {
        resolvedToken = null;
      }
    }

    final connectHeaders = <String, String>{};
    if (resolvedToken != null && resolvedToken.isNotEmpty) {
      connectHeaders['Authorization'] = 'Bearer $resolvedToken';
    }

    print('🔌 STOMP connecting to $resolvedUrl with headers: $connectHeaders');

    _stompClient = StompClient(
      config: StompConfig(
        url: resolvedUrl,
        onConnect: _onStompConnect,
        beforeConnect: () async {
          await Future.delayed(const Duration(milliseconds: 200));
        },
        onWebSocketError: (dynamic error) {
          print('❌ STOMP websocket error: $error');
        },
        onStompError: (StompFrame frame) {
          print('❌ STOMP error: ${frame.body}');
        },
        onDisconnect: (frame) {
          _handleDisconnect();
        },
        stompConnectHeaders: connectHeaders,
        webSocketConnectHeaders: connectHeaders,
        heartbeatIncoming: Duration(milliseconds: 15000),
        heartbeatOutgoing: Duration(milliseconds: 15000),

      ),
    );

    _stompClient!.activate();
  }

  void _onStompConnect(StompFrame frame) {
    print('🟢 STOMP connected: ${frame.headers}');
    _isConnected = true;
    _connectionController.add(true);

    _stompClient!.subscribe(
      destination: '/topic/locations',
      callback: (StompFrame f) {
        if (f.body != null && f.body!.isNotEmpty) {
          try {
            final data = jsonDecode(f.body!);
            _messageController.add(Map<String, dynamic>.from(data));
          } catch (e) {
            print('⚠️ Failed to parse /topic/locations: $e');
          }
        }
      },
    );

    _stompClient!.subscribe(
      destination: '/topic/eta',
      callback: (StompFrame f) {
        if (f.body != null && f.body!.isNotEmpty) {
          try {
            final data = jsonDecode(f.body!);
            _messageController.add({'topic': 'eta', 'payload': data});
          } catch (e) {
            print('⚠️ Failed to parse /topic/eta: $e');
          }
        }
      },
    );

    _stompClient!.subscribe(
      destination: '/topic/confidence',
      callback: (StompFrame f) {
        if (f.body != null && f.body!.isNotEmpty) {
          try {
            final data = jsonDecode(f.body!);
            _messageController.add({'topic': 'confidence', 'payload': data});
          } catch (e) {
            print('⚠️ Failed to parse /topic/confidence: $e');
          }
        }
      },
    );
  }

  void _handleDisconnect() {
    print('🔴 STOMP disconnected');
    _isConnected = false;
    _connectionController.add(false);
  }

  void _disconnect() {
    try {
      _stompClient?.deactivate();
    } catch (e) {
      print('⚠️ Error during stomp deactivate: $e');
    }
    _isConnected = false;
    _connectionController.add(false);
  }

  void _sendLocationUpdate(Map<String, dynamic> data) {
    if (!_isConnected || _stompClient == null || !(_stompClient!.connected ?? false)) {
      print('⚠️ STOMP not connected — cannot send location. Data=$data');
      return;
    }

    final payload = jsonEncode(data);
    try {
      _stompClient!.send(
        destination: '/app/location.update',
        body: payload,
      );
      print('📤 Sent location update: $payload');
    } catch (e) {
      print('❌ Error sending STOMP message: $e');
    }
  }
}
