

// class BusLocation {
//   final int busId;
//   final String busNumber;
//   final double latitude;
//   final double longitude;
//   final double speed;
//   final DateTime timestamp;

//   BusLocation({
//     required this.busId,
//     required this.busNumber,
//     required this.latitude,
//     required this.longitude,
//     required this.speed,
//     required this.timestamp,
//   });

//   factory BusLocation.fromJson(Map<String, dynamic> json) {
//     return BusLocation(
//       busId: json['busId'] is int ? json['busId'] : int.parse(json['busId'].toString()),
//       busNumber: json['busNumber']?.toString() ?? 'Bus-${json['busId']}',
//       latitude: json['latitude'] is double ? json['latitude'] : double.parse(json['latitude'].toString()),
//       longitude: json['longitude'] is double ? json['longitude'] : double.parse(json['longitude'].toString()),
//       speed: json['speed'] is double ? json['speed'] : (json['speed'] != null ? double.parse(json['speed'].toString()) : 0.0),
//       timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp'].toString()) : DateTime.now(),
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'busId': busId,
//       'busNumber': busNumber,
//       'latitude': latitude,
//       'longitude': longitude,
//       'speed': speed,
//       'timestamp': timestamp.toIso8601String(),
//     };
//   }
// }
class BusLocation {
  final int busId;
  final String busNumber;
  final double latitude;
  final double longitude;
  final double speed;
  final DateTime timestamp;
  final String? color; // admin-assigned color

  BusLocation({
    required this.busId,
    required this.busNumber,
    required this.latitude,
    required this.longitude,
    required this.speed,
    required this.timestamp,
    this.color,
  });

  factory BusLocation.fromJson(Map<String, dynamic> json) {
    final busData = json['bus'] ?? {};
    final busId = busData['busId'] ?? json['busId'];
    final busNumber = busData['busNumber'] ?? json['busNumber'];
    final busColor = busData['color'] ?? json['color'];

    return BusLocation(
      busId: busId is int ? busId : int.parse(busId.toString()),
      busNumber: busNumber?.toString() ?? 'Bus-$busId',
      latitude: json['latitude'] is double
          ? json['latitude']
          : double.parse(json['latitude'].toString()),
      longitude: json['longitude'] is double
          ? json['longitude']
          : double.parse(json['longitude'].toString()),
      speed: json['speed'] is double
          ? json['speed']
          : (json['speed'] != null ? double.parse(json['speed'].toString()) : 0.0),
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'].toString())
          : DateTime.now(),
      color: busColor?.toString() ?? "#4285F4",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'busId': busId,
      'busNumber': busNumber,
      'latitude': latitude,
      'longitude': longitude,
      'speed': speed,
      'timestamp': timestamp.toIso8601String(),
      'color': color,
    };
  }
}

