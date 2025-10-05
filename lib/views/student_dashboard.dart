// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import '../services/auth_service.dart';
// import '../services/web_socket_service.dart';
// import '../models/bus_location.dart';

// class StudentDashboard extends StatefulWidget {
//   const StudentDashboard({super.key});

//   @override
//   State<StudentDashboard> createState() => _StudentDashboardState();
// }

// class _StudentDashboardState extends State<StudentDashboard> {
//   List<BusLocation> _busLocations = [];
//   bool _isConnected = false;
//   LatLng _centerLocation = const LatLng(28.6139, 77.2090);
//   Map<int, String> _busETAs = {};
//   Map<int, double> _busConfidences = {};
//   StreamSubscription<Map<String, dynamic>>? _webSocketSubscription;
//   StreamSubscription<bool>? _connectionSubscription;
//   Completer<GoogleMapController> _mapController = Completer();
//   Set<Marker> _markers = {};

//   @override
//   void initState() {
//     super.initState();
//     _connectToWebSocket();
//   }

//   void _connectToWebSocket() {
//     WebSocketService.connect();
    
//     _connectionSubscription = WebSocketService.connectionStream.listen((connected) {
//       if (mounted) {
//         setState(() {
//           _isConnected = connected;
//         });
//       }
//     });
    
//     _webSocketSubscription = WebSocketService.messageStream.listen((message) {
//       if (mounted) {
//         setState(() {
//           if (message['type'] == 'location' || message['type'] == 'location_update') {
//             _handleLocationUpdate(message);
//           } else if (message['type'] == 'eta_update') {
//             _handleETAUpdate(message);
//           } else if (message['type'] == 'confidence_update') {
//             _handleConfidenceUpdate(message);
//           }
//         });
//       }
//     }, onError: (error) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('WebSocket error: $error')),
//         );
//       }
//     });
//   }

//   // ✅ FIXED VERSION
//   void _handleLocationUpdate(Map<String, dynamic> message) {
//     try {
//       // Extract bus info safely (nested bus object)
//       final busData = message['bus'] ?? {};
//       final busId = busData['busId'] ?? message['busId'];
//       final busNumber = busData['busNumber'] ?? message['busNumber'];

//       final location = BusLocation(
//         busId: busId is int ? busId : int.parse(busId.toString()),
//         busNumber: busNumber?.toString() ?? 'Bus-$busId',
//         latitude: message['latitude'] is double
//             ? message['latitude']
//             : double.parse(message['latitude'].toString()),
//         longitude: message['longitude'] is double
//             ? message['longitude']
//             : double.parse(message['longitude'].toString()),
//         speed: message['speed'] is double
//             ? message['speed']
//             : (message['speed'] != null
//                 ? double.parse(message['speed'].toString())
//                 : 0.0),
//         timestamp: message['timestamp'] != null
//             ? DateTime.parse(message['timestamp'].toString())
//             : DateTime.now(),
//       );

//       // Replace or add bus location
//       final index = _busLocations.indexWhere((bus) => bus.busId == location.busId);
//       if (index >= 0) {
//         _busLocations[index] = location;
//       } else {
//         _busLocations.add(location);
//       }

//       _updateMarkers();

//       // Move camera to first bus for now
//       if (_busLocations.isNotEmpty) {
//         _centerLocation = LatLng(
//           _busLocations.first.latitude,
//           _busLocations.first.longitude,
//         );
//         _moveCameraToLocation(_centerLocation);
//       }
//     } catch (e) {
//       print('❌ Error handling location update: $e');
//     }
//   }

//   void _updateMarkers() {
//     _markers.clear();
    
//     for (final location in _busLocations) {
//       final confidence = _busConfidences[location.busId] ?? 0.0;
//       final markerId = MarkerId('bus_${location.busId}');
      
//       _markers.add(Marker(
//         markerId: markerId,
//         position: LatLng(location.latitude, location.longitude),
//         icon: BitmapDescriptor.defaultMarkerWithHue(
//           _getConfidenceColor(confidence) == Colors.green 
//             ? BitmapDescriptor.hueGreen
//             : _getConfidenceColor(confidence) == Colors.orange
//               ? BitmapDescriptor.hueOrange
//               : BitmapDescriptor.hueRed,
//         ),
//         infoWindow: InfoWindow(
//           title: 'Bus ${location.busNumber}',
//           snippet: 'ETA: ${_getETAForBus(location.busId)}\nAccuracy: ${_getConfidenceForBus(location.busId)}',
//         ),
//       ));
//     }
    
//     if (mounted) {
//       setState(() {});
//     }
//   }

//   Future<void> _moveCameraToLocation(LatLng location) async {
//     final GoogleMapController controller = await _mapController.future;
//     controller.animateCamera(CameraUpdate.newLatLng(location));
//   }

//   void _handleETAUpdate(Map<String, dynamic> message) {
//     try {
//       final busId = message['busId'] is int ? message['busId'] : int.parse(message['busId'].toString());
//       final eta = message['eta']?.toString() ?? 'N/A';
//       _busETAs[busId] = eta;
//       _updateMarkers();
//     } catch (e) {
//       print('Error handling ETA update: $e');
//     }
//   }

//   void _handleConfidenceUpdate(Map<String, dynamic> message) {
//     try {
//       final busId = message['busId'] is int ? message['busId'] : int.parse(message['busId'].toString());
//       final confidence = message['confidence'] is double ? message['confidence'] : (message['confidence'] != null ? double.parse(message['confidence'].toString()) : 0.0);
//       _busConfidences[busId] = confidence;
//       _updateMarkers();
//     } catch (e) {
//       print('Error handling confidence update: $e');
//     }
//   }

//   String _getETAForBus(int busId) {
//     return _busETAs[busId] ?? 'Calculating...';
//   }

//   String _getConfidenceForBus(int busId) {
//     final confidence = _busConfidences[busId] ?? 0.0;
//     return '${(confidence * 100).toStringAsFixed(1)}%';
//   }

//   Color _getConfidenceColor(double confidence) {
//     if (confidence > 0.8) return Colors.green;
//     if (confidence > 0.5) return Colors.orange;
//     return Colors.red;
//   }

//   String _formatTime(DateTime timestamp) {
//     final now = DateTime.now();
//     final difference = now.difference(timestamp);
    
//     if (difference.inSeconds < 60) {
//       return '${difference.inSeconds}s ago';
//     } else if (difference.inMinutes < 60) {
//       return '${difference.inMinutes}m ago';
//     } else {
//       return '${difference.inHours}h ago';
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Live Bus Tracker'),
//         backgroundColor: Colors.green,
//         actions: [
//           IconButton(
//             icon: Icon(_isConnected ? Icons.wifi : Icons.wifi_off,
//                 color: _isConnected ? Colors.green : Colors.red),
//             onPressed: () {
//               if (!_isConnected) {
//                 WebSocketService.connect();
//               }
//             },
//           ),
//           IconButton(
//             icon: const Icon(Icons.logout),
//             onPressed: () async {
//               WebSocketService.disconnect();
//               await AuthService.logout();
//               Navigator.pushReplacementNamed(context, '/login');
//             },
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             color: _isConnected ? Colors.green[100] : Colors.red[100],
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(
//                   _isConnected ? Icons.wifi : Icons.wifi_off,
//                   size: 16,
//                   color: _isConnected ? Colors.green : Colors.red,
//                 ),
//                 const SizedBox(width: 8),
//                 Text(
//                   _isConnected 
//                     ? 'Live tracking ${_busLocations.length} bus(es)'
//                     : 'Connecting...',
//                   style: TextStyle(
//                     color: _isConnected ? Colors.green : Colors.red,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Expanded(
//             child: GoogleMap(
//               initialCameraPosition: CameraPosition(
//                 target: _centerLocation,
//                 zoom: 14.0,
//               ),
//               markers: _markers,
//               onMapCreated: (GoogleMapController controller) {
//                 _mapController.complete(controller);
//               },
//             ),
//           ),
//           Container(
//             height: 180,
//             decoration: BoxDecoration(
//               color: Colors.grey[100],
//               border: Border(top: BorderSide(color: Colors.grey[300]!)),
//             ),
//             child: _busLocations.isEmpty
//                 ? Center(
//                     child: Text(
//                       _isConnected ? 'No buses active' : 'Connecting to server...',
//                       style: TextStyle(
//                         color: Colors.grey[600],
//                         fontStyle: FontStyle.italic,
//                       ),
//                     ),
//                   )
//                 : ListView.builder(
//                     itemCount: _busLocations.length,
//                     itemBuilder: (context, index) {
//                       final bus = _busLocations[index];
//                       final confidence = _busConfidences[bus.busId] ?? 0.0;
//                       final eta = _getETAForBus(bus.busId);
                      
//                       return Card(
//                         margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                         child: ListTile(
//                           leading: Icon(Icons.directions_bus, 
//                               color: _getConfidenceColor(confidence)),
//                           title: Text('Bus ${bus.busNumber}'),
//                           subtitle: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text('ETA: $eta minutes'),
//                               Text('Speed: ${bus.speed.toStringAsFixed(1)} km/h'),
//                               Text(
//                                 'Accuracy: ${_getConfidenceForBus(bus.busId)}',
//                                 style: TextStyle(
//                                   color: _getConfidenceColor(confidence),
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                               Text(
//                                 'Updated: ${_formatTime(bus.timestamp)}',
//                                 style: const TextStyle(fontSize: 10),
//                               ),
//                             ],
//                           ),
//                           trailing: Text(
//                             '${bus.latitude.toStringAsFixed(4)}\n${bus.longitude.toStringAsFixed(4)}',
//                             style: const TextStyle(fontSize: 9),
//                             textAlign: TextAlign.right,
//                           ),
//                           onTap: () {
//                             _moveCameraToLocation(LatLng(bus.latitude, bus.longitude));
//                           },
//                         ),
//                       );
//                     },
//                   ),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _webSocketSubscription?.cancel();
//     _connectionSubscription?.cancel();
//     WebSocketService.disconnect();
//     super.dispose();
//   }
// }

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/auth_service.dart';
import '../services/web_socket_service.dart';
import '../models/bus_location.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  List<BusLocation> _busLocations = [];
  bool _isConnected = false;
  LatLng _centerLocation = const LatLng(28.6139, 77.2090);
  Map<int, String> _busETAs = {};
  Map<int, double> _busConfidences = {};
  StreamSubscription<Map<String, dynamic>>? _webSocketSubscription;
  StreamSubscription<bool>? _connectionSubscription;
  Completer<GoogleMapController> _mapController = Completer();
  Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _connectToWebSocket();
  }

  void _connectToWebSocket() {
    WebSocketService.connect();

    _connectionSubscription = WebSocketService.connectionStream.listen((connected) {
      if (mounted) {
        setState(() {
          _isConnected = connected;
        });
      }
    });

    _webSocketSubscription = WebSocketService.messageStream.listen((message) {
      if (!mounted) return;
      setState(() {
        if ((message.containsKey('bus') && message.containsKey('latitude')) ||
            message['type'] == 'location' ||
            message['type'] == 'location_update') {
          _handleLocationUpdate(message);
        } else if (message['type'] == 'eta_update') {
          _handleETAUpdate(message);
        } else if (message['type'] == 'confidence_update') {
          _handleConfidenceUpdate(message);
        }
      });
    }, onError: (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('WebSocket error: $error')),
        );
      }
    });
  }

  void _handleLocationUpdate(Map<String, dynamic> message) {
    try {
      final busData = message['bus'] ?? {};
      final busIdRaw = busData['busId'] ?? message['busId'];
      final busNumber = busData['busNumber'] ?? message['busNumber'];
      final busColor = busData['color']?.toString() ?? message['color']?.toString() ?? "#4285F4";

      final busId = busIdRaw is int ? busIdRaw : int.parse(busIdRaw.toString());
      final latitude = message['latitude'] is double
          ? message['latitude']
          : double.parse(message['latitude'].toString());
      final longitude = message['longitude'] is double
          ? message['longitude']
          : double.parse(message['longitude'].toString());
      final speed = message['speed'] != null
          ? (message['speed'] is double ? message['speed'] : double.parse(message['speed'].toString()))
          : 0.0;
      final timestamp = message['timestamp'] != null
          ? DateTime.parse(message['timestamp'].toString())
          : DateTime.now();

      final location = BusLocation(
        busId: busId,
        busNumber: busNumber?.toString() ?? 'Bus-$busId',
        latitude: latitude,
        longitude: longitude,
        speed: speed,
        timestamp: timestamp,
        color: busColor,
      );

      final index = _busLocations.indexWhere((b) => b.busId == location.busId);
      if (index >= 0) {
        _busLocations[index] = location;
      } else {
        _busLocations.add(location);
      }

      _updateMarkers();

      // Move camera to this bus
      _centerLocation = LatLng(location.latitude, location.longitude);
      _moveCameraToLocation(_centerLocation);
    } catch (e) {
      print('❌ Error handling location update: $e');
    }
  }

  void _updateMarkers() {
    _markers.clear();

    for (final location in _busLocations) {
      final markerId = MarkerId('bus_${location.busId}');
      final hue = _hexToHue(location.color ?? "#4285F4");
      final confidence = _busConfidences[location.busId] ?? 0.0;

      _markers.add(Marker(
        markerId: markerId,
        position: LatLng(location.latitude, location.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(hue),
        infoWindow: InfoWindow(
          title: 'Bus ${location.busNumber}',
          snippet:
              'ETA: ${_getETAForBus(location.busId)}\nAccuracy: ${_getConfidenceForBus(location.busId)}',
        ),
      ));
    }

    if (mounted) setState(() {});
  }

  Future<void> _moveCameraToLocation(LatLng location) async {
    final GoogleMapController controller = await _mapController.future;
    controller.animateCamera(CameraUpdate.newLatLng(location));
  }

  void _handleETAUpdate(Map<String, dynamic> message) {
    try {
      final busId = message['busId'] is int ? message['busId'] : int.parse(message['busId'].toString());
      final eta = message['eta']?.toString() ?? 'N/A';
      _busETAs[busId] = eta;
      _updateMarkers();
    } catch (e) {
      print('Error handling ETA update: $e');
    }
  }

  void _handleConfidenceUpdate(Map<String, dynamic> message) {
    try {
      final busId = message['busId'] is int ? message['busId'] : int.parse(message['busId'].toString());
      final confidence = message['confidence'] is double
          ? message['confidence']
          : (message['confidence'] != null ? double.parse(message['confidence'].toString()) : 0.0);
      _busConfidences[busId] = confidence;
      _updateMarkers();
    } catch (e) {
      print('Error handling confidence update: $e');
    }
  }

  String _getETAForBus(int busId) => _busETAs[busId] ?? 'Calculating...';
 String _getConfidenceForBus(int busId) {
  final confidence = _busConfidences[busId] ?? 0.0;
  return '${(confidence * 100).toStringAsFixed(1)}%';
}


  double _hexToHue(String hex) {
    final color = _hexToColor(hex);
    final hsv = HSVColor.fromColor(color);
    return hsv.hue;
  }

  Color _hexToColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence > 0.8) return Colors.green;
    if (confidence > 0.5) return Colors.orange;
    return Colors.red;
  }

  String _formatTime(DateTime timestamp) {
    final difference = DateTime.now().difference(timestamp);
    if (difference.inSeconds < 60) return '${difference.inSeconds}s ago';
    if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
    return '${difference.inHours}h ago';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Bus Tracker'),
        backgroundColor: Colors.green,
        actions: [
          IconButton(
            icon: Icon(_isConnected ? Icons.wifi : Icons.wifi_off,
                color: _isConnected ? Colors.green : Colors.red),
            onPressed: () {
              if (!_isConnected) WebSocketService.connect();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              WebSocketService.disconnect();
              await AuthService.logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            color: _isConnected ? Colors.green[100] : Colors.red[100],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _isConnected ? Icons.wifi : Icons.wifi_off,
                  size: 16,
                  color: _isConnected ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  _isConnected
                      ? 'Live tracking ${_busLocations.length} bus(es)'
                      : 'Connecting...',
                  style: TextStyle(
                    color: _isConnected ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _centerLocation,
                zoom: 14.0,
              ),
              markers: _markers,
              onMapCreated: (controller) {
                _mapController.complete(controller);
              },
            ),
          ),
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: Colors.grey[100],
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
            ),
            child: _busLocations.isEmpty
                ? Center(
                    child: Text(
                      _isConnected ? 'No buses active' : 'Connecting to server...',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: _busLocations.length,
                    itemBuilder: (context, index) {
                      final bus = _busLocations[index];
                      final confidence = _busConfidences[bus.busId] ?? 0.0;
                      final eta = _getETAForBus(bus.busId);

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _hexToColor(bus.color ?? "#4285F4"),
                            radius: 14,
                            child: const Icon(Icons.directions_bus, size: 14, color: Colors.white),
                          ),
                          title: Text('Bus ${bus.busNumber}'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Text('ETA: $eta minutes'),
                              Text('ETA: $eta'),
                              Text('Speed: ${bus.speed.toStringAsFixed(1)} km/h'),
                              Text(
                                'Accuracy: ${_getConfidenceForBus(bus.busId)}',
                                style: TextStyle(
                                  color: _getConfidenceColor(confidence),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Updated: ${_formatTime(bus.timestamp)}',
                                style: const TextStyle(fontSize: 10),
                              ),
                            ],
                          ),
                          trailing: Text(
                            '${bus.latitude.toStringAsFixed(4)}\n${bus.longitude.toStringAsFixed(4)}',
                            style: const TextStyle(fontSize: 9),
                            textAlign: TextAlign.right,
                          ),
                          onTap: () {
                            _moveCameraToLocation(LatLng(bus.latitude, bus.longitude));
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _webSocketSubscription?.cancel();
    _connectionSubscription?.cancel();
    WebSocketService.disconnect();
    super.dispose();
  }
}
