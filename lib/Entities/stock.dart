// lib/Entities/stock.dart
class Stock {
  final int id;
  final String nombre;
  final double stockActual;
  final double precioVenta;
  final double costoPromedio;
  final double stockMinimo;

  Stock({
    required this.id,
    required this.nombre,
    required this.stockActual,
    required this.precioVenta,
    required this.costoPromedio,
    required this.stockMinimo,
  });

  factory Stock.fromJson(Map<String, dynamic> json) {
    return Stock(
      id: int.tryParse(json["id"].toString()) ?? 0,

      nombre: json["producto_nombre"]?.toString() ?? "",

      stockActual:
          double.tryParse(json["stock_actual"]?.toString() ?? "0") ?? 0,

      stockMinimo:
          double.tryParse(json["stock_minimo"]?.toString() ?? "0") ?? 0,

      // tu API no envía precio
      precioVenta:
          double.tryParse(json["precio_venta"]?.toString() ?? "0") ?? 0,

      costoPromedio:
          double.tryParse(json["costo_promedio"]?.toString() ?? "0") ?? 0,
    );
  }
}
