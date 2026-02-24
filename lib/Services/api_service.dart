// lib/Services/api_service.dart
class ApiConfig {
  static const String baseUrl = bool.fromEnvironment('dart.vm.product')
      ? 'https://posback-forrdr.onrender.com'
      : "http://localhost:8000";
}
