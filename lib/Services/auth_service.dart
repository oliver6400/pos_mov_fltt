// lib/Services/auth_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'api_service.dart';

class AuthService {
  static Future<Map<String, dynamic>?> login(
    String username,
    String password,
  ) async {
    try {
      final url = Uri.parse("${ApiConfig.baseUrl}/api/token/");
      debugPrint("URL LOGIN: $url");
      debugPrint("Enviando: $username - $password");

      final response = await http
          .post(
            url,
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({"username": username, "password": password}),
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw Exception(
              'El servidor no responde. Verifica tu conexión e intenta de nuevo.',
            ),
          );

      debugPrint("ESTATUS: ${response.statusCode}");
      debugPrint("BODY: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      // Credenciales incorrectas
      if (response.statusCode == 401) {
        return null;
      }

      throw Exception('Error en el servidor: ${response.statusCode}');
    } on SocketException catch (e) {
      // Error de conexión (servidor no disponible)
      debugPrint('Error de conexión: $e');
      throw Exception('Servidor no conectado');
    } catch (e) {
      // Log detallado en consola
      debugPrint('Error en login: $e');

      // Si el error ya tiene un mensaje amable, lo pasamos
      if (e.toString().contains('Usuario o contraseña') ||
          e.toString().contains('El servidor no responde') ||
          e.toString().contains('Servidor no conectado')) {
        rethrow;
      }

      // Para otros errores, mostrar mensaje genérico
      debugPrint('Error completo: ${e.toString()}');
      throw Exception('No se pudo conectar con el servidor');
    }
  }
}
