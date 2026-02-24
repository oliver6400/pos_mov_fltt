// lib/Entities/sucursal.dart
class Sucursal {
  final int id;
  final String nombre;
  final String direccion;
  final String ciudad;

  Sucursal({
    required this.id,
    required this.nombre,
    required this.direccion,
    required this.ciudad,
  });

  factory Sucursal.fromJson(Map<String, dynamic> json) {
    return Sucursal(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      nombre: json['nombre']?.toString() ?? '',
      direccion: json['direccion']?.toString() ?? '',
      ciudad: _parseCiudad(json['ciudad']),
    );
  }

  static String _parseCiudad(dynamic ciudadJson) {
    if (ciudadJson == null) return '';

    // Si viene como objeto
    if (ciudadJson is Map) {
      return ciudadJson['nombre']?.toString() ?? '';
    }

    // Si viene como int (id)
    if (ciudadJson is int) {
      return ciudadJson.toString();
    }

    return ciudadJson.toString();
  }

  @override
  String toString() => '$nombre - $ciudad';
}
