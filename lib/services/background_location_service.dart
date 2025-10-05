// import 'dart:async';
// import 'package:flutter/foundation.dart';
// import 'package:geolocator/geolocator.dart';
// import 'auth_service.dart';
// import 'web_socket_service.dart';

// class BackgroundLocationService {
//   static Position? _lastPosition;
//   static StreamSubscription<Position>? _positionStream;
//   static bool _isTracking = false;
//   static int? _currentBusId;
//   static String? _driverId;
//   static Timer? _simulationTimer;

//   /// Checks/requests location permissions.
//   static Future<bool> _checkPermissions() async {
//     final serviceEnabled = await Geolocator.isLocationServiceEnabled();
//     if (!serviceEnabled) {
//       if (kDebugMode) print('Location services are disabled.');
//       return false;
//     }

//     var permission = await Geolocator.checkPermission();
//     if (permission == LocationPermission.denied) {
//       permission = await Geolocator.requestPermission();
//       if (permission == LocationPermission.denied) {
//         if (kDebugMode) print('Location permissions are denied');
//         return false;
//       }
//     }

//     if (permission == LocationPermission.deniedForever) {
//       if (kDebugMode) print('Location permissions are permanently denied');
//       return false;
//     }

//     return true;
//   }

//   /// Start tracking for a specific bus
//   static Future<void> startTracking(int busId) async {
//     if (_isTracking) return;

//     _currentBusId = busId;
//     _isTracking = true;

//     // Get driver ID from AuthService
//     try {
//       final user = await AuthService.getCurrentUser();
//       if (user != null && user.id != null) {
//         _driverId = user.id.toString();
//       } else {
//         _driverId = 'unknown';
//       }
//     } catch (e) {
//       _driverId = 'unknown';
//     }

//     // Connect websocket before sending updates
//     await WebSocketService.connect();

//     // Permissions + GPS
//     final hasPermission = await _checkPermissions();
//     final hasGps = await Geolocator.isLocationServiceEnabled();

//     if (hasGps && hasPermission) {
//       _startRealTracking();
//     } else {
//       _startSimulatedTracking();
//     }
//   }

//   /// Real GPS-based tracking
//   static void _startRealTracking() async {
//     try {
//       _lastPosition = await Geolocator.getCurrentPosition(
//         desiredAccuracy: LocationAccuracy.bestForNavigation,
//       );
//       await _sendLocationUpdate(_lastPosition!);
//     } catch (e) {
//       if (kDebugMode) print('Error getting initial position: $e');
//     }

//     _positionStream = Geolocator.getPositionStream(
//       locationSettings: const LocationSettings(
//         accuracy: LocationAccuracy.bestForNavigation,
//         distanceFilter: 10,
//       ),
//     ).listen((Position position) async {
//       _lastPosition = position;
//       await _sendLocationUpdate(position);
//     }, onError: (error) {
//       if (kDebugMode) print('Location stream error: $error');
//     });
//   }

//   /// Simulated tracking if GPS/permission not available
//   static void _startSimulatedTracking() {
//     double lat = 28.6139; // New Delhi
//     double lng = 77.2090;

//     _simulationTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
//       lat += 0.0001;
//       lng += 0.0001;

//       final simulatedPosition = Position(
//         longitude: lng,
//         latitude: lat,
//         timestamp: DateTime.now(),
//         accuracy: 10.0,
//         altitude: 0.0,
//         heading: 90.0,
//         speed: 10.0,
//         speedAccuracy: 1.0,
//         altitudeAccuracy: 0.0,
//         headingAccuracy: 0.0,
//       );

//       _lastPosition = simulatedPosition;
//       await _sendLocationUpdate(simulatedPosition);

//       if (kDebugMode) {
//         print('Simulated location: $lat, $lng');
//       }
//     });
//   }

//   /// Sends a single location update
//   static Future<void> _sendLocationUpdate(Position position) async {
//     if (_currentBusId == null) return;

//     WebSocketService.sendLocationUpdate(
//       busId: _currentBusId!,
//       driverId: _driverId ?? 'unknown',
//       latitude: position.latitude,
//       longitude: position.longitude,
//       speed: position.speed,
//       heading: position.heading,
//       accuracy: position.accuracy,
//     );
//   }

//   /// Stop everything and clean up
//   static void stopTracking() {
//     _positionStream?.cancel();
//     _positionStream = null;

//     _simulationTimer?.cancel();
//     _simulationTimer = null;

//     _isTracking = false;
//     _currentBusId = null;
//     _lastPosition = null;

//     WebSocketService.disconnect();
//   }

//   /// Getters
//   static bool get isTracking => _isTracking;
//   static Position? get lastPosition => _lastPosition;
// }
// lib/services/background_location_service.dart
import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:mark_gps5/services/web_socket_service.dart';
import 'package:mark_gps5/services/auth_service.dart';

class BackgroundLocationService {
  // Static API compatible with old UI
  static Position? lastPosition;
  static bool _isTracking = false;
  static Timer? _timer;
  static int? _busId;
  static String? _driverId;
  static String _serverUrl = 'ws://192.168.31.41:8080/ws'; // default, override if needed

  /// Initialize optional server url override
  static void init({String? serverUrl}) {
    if (serverUrl != null && serverUrl.isNotEmpty) {
      _serverUrl = serverUrl;
    }
  }

  /// Start tracking — same signature as older code: startTracking(busId)
  static Future<void> startTracking(int busId) async {
    _busId = busId;

    // get driver id from AuthService (if stored)
    try {
      final user = await AuthService.getCurrentUser();
  _driverId = user?.id ?? 'unknown';

    } catch (_) {
      _driverId = 'unknown';
    }

    // Connect STOMP if not connected
    try {
      final token = await AuthService.getToken();
      await WebSocketService.connect(wsUrl: _serverUrl, token: token);
    } catch (e) {
      // If connect wrapper fails, still proceed; send will no-op until connected
      print('⚠️ Error connecting websocket in startTracking: $e');
    }

    _isTracking = true;
    _timer?.cancel();

    // Permission check - best to ask app to request before calling startTracking
    bool hasPermission = true;
    try {
      final p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied || p == LocationPermission.deniedForever) {
        final req = await Geolocator.requestPermission();
        if (req == LocationPermission.denied || req == LocationPermission.deniedForever) {
          hasPermission = false;
          print('⚠️ Location permission not granted');
        }
      }
    } catch (e) {
      print('⚠️ Permission check error: $e');
    }

    // Start periodic timer (10s)
    _timer = Timer.periodic(const Duration(seconds: 10), (_) async {
      if (!_isTracking) return;
      try {
        if (!hasPermission) return;

        final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.bestForNavigation,
        );

        lastPosition = pos;

        // convert speed from m/s to km/h? (backend expects float; keep as m/s to match earlier)
        final data = {
          'type': 'location_update',
          'busId': _busId,
          'driverId': _driverId ?? 'unknown',
          'latitude': pos.latitude,
          'longitude': pos.longitude,
          'speed': pos.speed ?? 0.0,
          'heading': pos.heading ?? 0.0,
          'accuracy': pos.accuracy ?? 0.0,
          'timestamp': DateTime.now().toUtc().toIso8601String(),
        };

        WebSocketService.sendLocationUpdate(data);
      } catch (e) {
        print('⚠️ Error fetching/sending location: $e');
      }
    });

    print('🚀 BackgroundLocationService started for busId=$_busId driver=$_driverId');
  }

  /// Stop tracking
  static void stopTracking() {
    _timer?.cancel();
    _isTracking = false;
    print('🛑 BackgroundLocationService stopped');
    // Keep WebSocket connected or disconnect depending on app flow
    // if you want to close WS on stopTracking: uncomment next line:
    // WebSocketService.disconnect();
  }

  /// Toggle full dispose (close ws)
  static void dispose() {
    stopTracking();
    WebSocketService.disconnect();
  }

  /// Return if currently tracking
  static bool get isTracking => _isTracking;
}
