// lib/Entities/user.dart
class User {
  final String username;
  final String nombre;
  final String apellido;
  final String role;
  final String accessToken;

  User({
    required this.username,
    required this.nombre,
    required this.apellido,
    required this.role,
    required this.accessToken,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      username: json['user']['username'] ?? '',
      nombre: json['user']['nombre'] ?? '',
      apellido: json['user']['apellido'] ?? '',
      role: json['user']['rol']['nombre'] ?? '',
      accessToken: json['access'] ?? '',
    );
  }
}
