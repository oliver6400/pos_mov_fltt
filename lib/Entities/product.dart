// lib/Entities/product.dart
class Product {
  final int id;
  final String nombre;
  final String codigoBarras;
  final String codigo;
  final String unidad;
  final double precioVenta;
  final double costoPromedio;
  final bool activo;

  Product({
    required this.id,
    required this.nombre,
    required this.codigoBarras,
    required this.codigo,
    required this.unidad,
    required this.precioVenta,
    required this.costoPromedio,
    required this.activo,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: int.tryParse(json["id"].toString()) ?? 0,
      nombre: json["nombre"]?.toString() ?? "",
      codigoBarras: json["codigo_barras"]?.toString() ?? "",
      codigo: json["codigo"]?.toString() ?? "",
      unidad: json["unidad"]?.toString() ?? "",
      precioVenta:
          double.tryParse(json["precio_venta"]?.toString() ?? "0") ?? 0,
      costoPromedio:
          double.tryParse(json["costo_promedio"]?.toString() ?? "0") ?? 0,
      activo:
          json["activo"] == true ||
          json["activo"]?.toString() == "true" ||
          json["activo"]?.toString() == "1",
    );
  }
}
