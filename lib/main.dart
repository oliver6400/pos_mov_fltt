// lib/main.dart
import 'package:flutter/material.dart';
import 'package:tiendaapp/Presentation/stock/vista_stock.dart';
import 'package:tiendaapp/Presentation/auth/login.dart';
import 'package:tiendaapp/Presentation/auth/ingreso.dart';
import 'package:tiendaapp/Presentation/Rol/index.dart';
import 'package:tiendaapp/Services/user_session.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await UserSession.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'tienda',
      theme: ThemeData(primarySwatch: Colors.blue),

      initialRoute: UserSession.isLogged ? entrada() : loginRoute(),

      routes: {
        "/login": (context) => Login(),
        "/entrada": (context) => Bienvenida(),
        "/rol": (context) => Rol(),
        "/stock": (context) => VistaStock(),
      },
    );
  }
}

String loginRoute() => '/login';
String entrada() => '/entrada';
String rol() => '/rol';
String stock() => '/stock';
