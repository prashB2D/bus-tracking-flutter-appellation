class Bus {
  final int busId;
  final String busNumber;
  final String color;
  final String route;

  Bus({
    required this.busId,
    required this.busNumber,
    required this.color,
    required this.route,
  });

  factory Bus.fromJson(Map<String, dynamic> json) {
    return Bus(
      busId: json['busId'] ?? json['bus_id'] ?? 0,
      busNumber: json['busNumber'] ?? json['bus_number'] ?? '',
      color: json['color'] ?? '',
      route: json['route'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'busId': busId,
        'busNumber': busNumber,
        'color': color,
        'route': route,
      };
}