// lib/Entities/venta.dart
class Venta {
  final int id;
  final DateTime fechaHora;
  final double total;
  final int sucursalId;

  Venta({
    required this.id,
    required this.fechaHora,
    required this.total,
    required this.sucursalId,
  });

  factory Venta.fromJson(Map<String, dynamic> json) {
    return Venta(
      id: json['id'],
      fechaHora: DateTime.parse(json['fecha_hora']),
      total: double.parse(json['total_neto'].toString()),
      sucursalId: json['sucursal'],
    );
  }
}
