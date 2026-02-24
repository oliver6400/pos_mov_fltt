// lib/Services/product_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:tiendaapp/Entities/product.dart';
import 'api_service.dart';
import 'user_session.dart';

class ProductService {
  // Obtener todos los productos
  static Future<List<Product>> obtenerProductos() async {
    try {
      debugPrint("⏳ Iniciando carga de productos");
      debugPrint("🔑 TOKEN ACTUAL: ${UserSession.token}");

      if (UserSession.token == null) {
        debugPrint('❌ ADVERTENCIA: Token no disponible');
        throw Exception("Token no disponible");
      }

      final url = Uri.parse("${ApiConfig.baseUrl}/inventario/productos/");
      debugPrint("URL PRODUCTOS: $url");

      final response = await http
          .get(
            url,
            headers: {
              "Authorization": "Bearer ${UserSession.token}",
              "Content-Type": "application/json",
            },
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              debugPrint(
                '❌ ADVERTENCIA: El servidor no responde después de 10 segundos',
              );
              throw Exception(
                'El servidor no responde. Verifica tu conexión e intenta de nuevo.',
              );
            },
          );

      debugPrint("ESTATUS HTTP: ${response.statusCode}");

      if (response.statusCode == 200) {
        debugPrint("✅ Productos cargados correctamente");
        debugPrint("📋 JSON COMPLETO: ${response.body}");
        final List<dynamic> data = jsonDecode(response.body);

        debugPrint("📦 Total de productos: ${data.length}");

        final products = data.map((item) => Product.fromJson(item)).toList();
        debugPrint(
          "✅ Productos parseados correctamente - Nombres: ${products.map((p) => p.nombre).join(', ')}",
        );

        return products;
      }

      if (response.statusCode == 401) {
        debugPrint('❌ ADVERTENCIA: token expirado');
        throw Exception('Token expirado. Por favor, inicia sesión nuevamente.');
      }

      debugPrint(
        '❌ ADVERTENCIA: Error en el servidor - Código ${response.statusCode}',
      );
      debugPrint('Respuesta del servidor: ${response.body}');
      throw Exception('Error en el servidor: ${response.statusCode}');
    } catch (e) {
      debugPrint('Error al obtener productos: $e');
      rethrow;
    }
  }
}
