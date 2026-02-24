// lib/Services/sucursal_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import '../Entities/sucursal.dart';
import 'api_service.dart';
import 'user_session.dart';

class SucursalService {
  static Future<List<Sucursal>> obtenerSucursales() async {
    try {
      debugPrint('⏳ Iniciando carga de sucursales');
      debugPrint("🔑 TOKEN ACTUAL: ${UserSession.token}");

      if (UserSession.token == null) {
        debugPrint('❌ ADVERTENCIA: Token no disponible');
        throw Exception("Token no disponible");
      }
      final url = Uri.parse("${ApiConfig.baseUrl}/negocio/sucursales/");
      debugPrint("📍 URL SUCURSALES: $url");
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
        debugPrint("✅ Sucursales cargadas correctamente");
        debugPrint("📋 JSON COMPLETO: ${response.body}");
        final List<dynamic> jsonList = jsonDecode(response.body);

        debugPrint("🏢 Total de sucursales: ${jsonList.length}");

        final sucursales = jsonList
            .map((json) => Sucursal.fromJson(json))
            .toList();

        debugPrint(
          "✅ Sucursales parseadas correctamente - Sucursales: ${sucursales.map((s) => s.nombre).join(', ')}",
        );

        return sucursales;
      }

      if (response.statusCode == 401) {
        debugPrint('❌ ADVERTENCIA: Token expirado (401)');
        throw Exception('Token expirado. Por favor inicia sesión de nuevo.');
      }

      debugPrint("❌ ADVERTENCIA: Error HTTP ${response.statusCode}");
      debugPrint("📄 Respuesta del servidor: ${response.body}");
      throw Exception('Error al obtener sucursales: ${response.statusCode}');
    } catch (e) {
      debugPrint('❌ ERROR en obtenerSucursales: $e');
      rethrow;
    }
  }
}
