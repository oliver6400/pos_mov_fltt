// lib/Presentation/auth/login.dart
import 'package:flutter/material.dart';
import 'package:tiendaapp/Entities/user.dart';
import 'package:tiendaapp/main.dart';
import 'package:tiendaapp/Services/auth_service.dart';
import 'package:tiendaapp/Services/user_session.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  Future<void> _login() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      if (_usernameController.text.isEmpty ||
          _passwordController.text.isEmpty) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Por favor, complete todos los campos';
        });
        return;
      }

      final response = await AuthService.login(
        _usernameController.text,
        _passwordController.text,
      );
      debugPrint("LOGIN RESPONSE: $response");
      if (!mounted) return; // 🔐 protección obligatoria

      if (response == null) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Usuario o contraseña incorrectos';
        });
        return;
      }

      // guardar sesion
      final newUser = User.fromJson(response);
      final token = response['access'];
      await UserSession.setUser(newUser, token);

      setState(() {
        _isLoading = false;
      });
      if (UserSession.user!.role != 'Admin' &&
          UserSession.user!.role != 'Supervisor' &&
          UserSession.user!.role != 'SuperAdmin') {
        setState(() {
          _errorMessage = 'No tienes permisos para acceder a esta aplicación';
        });
        return;
      }
      Navigator.pushReplacementNamed(context, entrada());
    } catch (e) {
      debugPrint("ERROR LOGIN: $e");
      if (!mounted) return; // 🔐 protección obligatoria
      setState(() {
        _isLoading = false;
        _errorMessage = 'No se pudo conectar al servidor';
      });
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login Tienda')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.store, size: 80, color: Colors.blue),
              const SizedBox(height: 20),
              TextField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Usuario',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  border: const OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),

              if (_errorMessage != null)
                Text(_errorMessage!, style: const TextStyle(color: Colors.red)),

              const SizedBox(height: 20),
              _isLoading
                  ? const CircularProgressIndicator()
                  : SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _login,
                        child: const Text("Iniciar sesión"),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
