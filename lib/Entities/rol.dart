// lib/Entities/rol.dart
class Role {
  final String id;
  final String name;
  final String creado;

  Role({required this.id, required this.name, required this.creado});

  factory Role.fromJson(Map<String, dynamic> json) {
    return Role(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      creado: json['creado'] ?? '',
    );
  }
}
