// lib/Services/ventas_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:tiendaapp/Entities/venta.dart';
import 'api_service.dart';
import 'user_session.dart';

class VentasService {
  // Obtener ventas de una sucursal específica
  static Future<List<Venta>> obtenerVentasPorSucursal(int sucursalId) async {
    try {
      debugPrint("TOKEN ACTUAL: ${UserSession.token}");
      debugPrint('⏳ Iniciando carga de ventas para sucursal ID: $sucursalId');

      if (UserSession.token == null) {
        debugPrint('❌ ADVERTENCIA: No hay token de autenticación');
        throw Exception('No hay token de autenticación');
      }

      final url = Uri.parse(
        "${ApiConfig.baseUrl}/ventas/ventas/?sucursal=$sucursalId",
      );
      debugPrint("📍 URL VENTAS: $url");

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
        debugPrint("✅ Ventas cargadas correctamente");
        debugPrint("📋 JSON COMPLETO: ${response.body}");
        final data = jsonDecode(response.body);

        final List<dynamic> jsonList = data is List
            ? data
            : data["results"] ?? [];

        debugPrint("📦 Total de ventas: ${jsonList.length}");

        final ventas = jsonList.map((item) => Venta.fromJson(item)).toList();

        debugPrint(
          "✅ Ventas parseadas correctamente - IDs: ${ventas.map((v) => v.id).join(', ')}",
        );

        return ventas;
      } else {
        debugPrint(
          '❌ ERROR AL CARGAR VENTAS - Código HTTP: ${response.statusCode} - Respuesta: ${response.body}',
        );
        throw Exception('Error al cargar las ventas. Intenta de nuevo.');
      }
    } catch (e) {
      debugPrint('❌ EXCEPCIÓN AL CARGAR VENTAS: $e');
      throw Exception('Error al cargar las ventas: $e');
    }
  }

  // Obtener ventas de una sucursal específica por fecha
  static Future<List<Venta>> obtenerVentasPorFecha(
    int sucursalId,
    DateTime fecha,
  ) async {
    try {
      debugPrint("TOKEN ACTUAL: ${UserSession.token}");
      debugPrint(
        '⏳ Iniciando carga de ventas para sucursal ID: $sucursalId y fecha: $fecha',
      );

      if (UserSession.token == null) {
        debugPrint('❌ ADVERTENCIA: No hay token de autenticación');
        throw Exception('No hay token de autenticación');
      }

      final fechaFormateada =
          "${fecha.year}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}";

      final url = Uri.parse(
        "${ApiConfig.baseUrl}/ventas/ventas/?sucursal=$sucursalId&fecha=$fechaFormateada",
      );
      debugPrint("📍 URL VENTAS POR FECHA: $url");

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
        debugPrint("✅ Ventas cargadas correctamente");
        debugPrint("📋 JSON COMPLETO: ${response.body}");
        final data = jsonDecode(response.body);

        final List<dynamic> jsonList = data is List
            ? data
            : data["results"] ?? [];

        debugPrint("📦 Total de ventas: ${jsonList.length}");

        final ventas = jsonList.map((item) => Venta.fromJson(item)).toList();

        debugPrint(
          "✅ Ventas parseadas correctamente - IDs: ${ventas.map((v) => v.id).join(', ')}",
        );

        return ventas;
      } else {
        debugPrint(
          '❌ ERROR AL CARGAR VENTAS POR FECHA - Código HTTP: ${response.statusCode} - Respuesta: ${response.body}',
        );
        throw Exception(
          'Error al cargar las ventas por fecha. Intenta de nuevo.',
        );
      }
    } catch (e) {
      debugPrint('❌ EXCEPCIÓN AL CARGAR VENTAS POR FECHA: $e');
      throw Exception('Error al cargar las ventas por fecha: $e');
    }
  }
}
