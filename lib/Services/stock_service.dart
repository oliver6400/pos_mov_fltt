// lib/Services/stock_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:tiendaapp/Entities/stock.dart';
import 'api_service.dart';
import 'user_session.dart';

class StockService {
  // Obtener stock de una sucursal específica
  static Future<List<Stock>> obtenerStockPorSucursal(int sucursalId) async {
    try {
      debugPrint("TOKEN ACTUAL: ${UserSession.token}");
      debugPrint('⏳ Iniciando carga de stock para sucursal ID: $sucursalId');

      if (UserSession.token == null) {
        debugPrint('❌ ADVERTENCIA: No hay token de autenticación');
        throw Exception('No hay token de autenticación');
      }

      final url = Uri.parse(
        "${ApiConfig.baseUrl}/inventario/inventarios/?sucursal=$sucursalId",
      );
      debugPrint("📍 URL STOCK: $url");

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
              throw Exception('El servidor no responde. Intenta de nuevo.');
            },
          );

      debugPrint("📊 ESTATUS HTTP: ${response.statusCode}");

      if (response.statusCode == 200) {
        debugPrint("✅ Stock cargado correctamente");
        debugPrint("📋 JSON COMPLETO: ${response.body}");
        final data = jsonDecode(response.body);

        final List<dynamic> jsonList = data is List
            ? data
            : data["results"] ?? [];

        debugPrint("📦 Total de productos: ${jsonList.length}");

        final stocks = jsonList.map((item) => Stock.fromJson(item)).toList();

        debugPrint(
          "✅ Stock parseado correctamente - Productos: ${stocks.map((s) => s.nombre).join(', ')}",
        );

        return stocks;
      }

      if (response.statusCode == 401) {
        debugPrint('❌ ADVERTENCIA: Token expirado (401)');
        throw Exception('Token expirado. Por favor inicia sesión de nuevo.');
      }

      debugPrint("❌ ADVERTENCIA: Error HTTP ${response.statusCode}");
      debugPrint("📄 Respuesta del servidor: ${response.body}");
      throw Exception('Error al obtener stock: ${response.statusCode}');
    } catch (e) {
      debugPrint('❌ ERROR en obtenerStockPorSucursal: $e');
      rethrow;
    }
  }

  // Obtener stock de la sucursal actual
  static Future<List<Stock>> obtenerStockActual() async {
    if (UserSession.sucursalSeleccionada == null) {
      debugPrint('❌ ADVERTENCIA: No hay sucursal seleccionada');
      throw Exception('No hay sucursal seleccionada');
    }
    debugPrint(
      '📌 Obteniendo stock de sucursal: ${UserSession.sucursalSeleccionada!.nombre} (ID: ${UserSession.sucursalSeleccionada!.id})',
    );
    return obtenerStockPorSucursal(UserSession.sucursalSeleccionada!.id);
  }
}
