class User {
  final String id;
  final String username;
  final String name;
  final String role;
  final String? busId;
  final String? token;

  User({
    required this.id,
    required this.username,
    required this.name,
    required this.role,
    this.busId,
    this.token,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['userId']?.toString() ?? json['id']?.toString() ?? '',
      username: json['username'] ?? json['userId'] ?? '',
      name: json['name'] ?? json['userId'] ?? '',
      role: json['role'] ?? '',
      busId: json['busId']?.toString(),
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'name': name,
      'role': role,
      'busId': busId,
      'token': token,
    };
  }
}