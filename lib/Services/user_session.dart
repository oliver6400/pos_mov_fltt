// lib/Services/user_session.dart
import 'package:shared_preferences/shared_preferences.dart';
import '../Entities/user.dart';
import '../Entities/sucursal.dart';

class UserSession {
  static User? user;
  static String? token;
  static Sucursal? sucursalSeleccionada;
  static late SharedPreferences _prefs;

  // Inicializar SharedPreferences
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await load();
  }

  // Guardar usuario y token
  static Future<void> setUser(User newUser, String newToken) async {
    user = newUser;
    token = newToken;

    // Persistir en SharedPreferences
    await _prefs.setString('user_nombre', newUser.nombre.toString());
    await _prefs.setString('user_apellido', newUser.apellido.toString());
    await _prefs.setString('user_username', newUser.username.toString());
    await _prefs.setString('user_role', newUser.role.toString());
    await _prefs.setString('token', newToken.toString());
  }

  // Guardar sucursal seleccionada
  static Future<void> setSucursal(Sucursal sucursal) async {
    sucursalSeleccionada = sucursal;
    // Guardar id como int cuando sea posible, pero también guardar su representación en string
    await _prefs.setInt('sucursal_id', sucursal.id);
    await _prefs.setString('sucursal_id_str', sucursal.id.toString());
    await _prefs.setString('sucursal_nombre', sucursal.nombre.toString());
    await _prefs.setString('sucursal_direccion', sucursal.direccion.toString());
    await _prefs.setString('sucursal_ciudad', sucursal.ciudad.toString());
  }

  // Cargar usuario y token desde SharedPreferences
  static Future<void> load() async {
    // Leer de SharedPreferences tolerando tipos mixtos (p. ej. int almacenado accidentalmente como String)
    final nombre = _prefs.getString('user_nombre');
    final apellido = _prefs.getString('user_apellido');
    final username = _prefs.getString('user_username');
    final role = _prefs.getString('user_role');
    final savedToken = _prefs.getString('token');

    if (nombre != null &&
        apellido != null &&
        username != null &&
        role != null &&
        savedToken != null) {
      user = User(
        username: username,
        nombre: nombre,
        apellido: apellido,
        role: role,
        accessToken: savedToken,
      );
      token = savedToken;
    }

    // Cargar sucursal si existe
    // Manejar posibles variaciones en el tipo guardado para el id
    final sucursalId = _prefs.getInt('sucursal_id');

    if (sucursalId != null) {
      final sucursalNombre = _prefs.getString('sucursal_nombre') ?? '';
      final sucursalDireccion = _prefs.getString('sucursal_direccion') ?? '';
      final sucursalCiudad = _prefs.getString('sucursal_ciudad') ?? '';

      sucursalSeleccionada = Sucursal(
        id: sucursalId,
        nombre: sucursalNombre,
        direccion: sucursalDireccion,
        ciudad: sucursalCiudad,
      );
    }
  }

  static void clear() async {
    user = null;
    token = null;
    sucursalSeleccionada = null;

    // Limpiar SharedPreferences
    await _prefs.remove('user_nombre');
    await _prefs.remove('user_apellido');
    await _prefs.remove('user_username');
    await _prefs.remove('user_role');
    await _prefs.remove('user_access_token');
    await _prefs.remove('token');
    await _prefs.remove('sucursal_id');
    await _prefs.remove('sucursal_nombre');
    await _prefs.remove('sucursal_direccion');
    await _prefs.remove('sucursal_ciudad');
  }

  static bool get isLogged => token != null && user != null;
}
