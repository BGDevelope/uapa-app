import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Lista de usuarios (se cargará desde almacenamiento local)
List<Map<String, dynamic>> fakeDatabase = [];

/// Cargar la base de datos desde SharedPreferences al iniciar la app
Future<void> loadDatabase() async {
  final prefs = await SharedPreferences.getInstance();
  final String? storedData = prefs.getString('users');

  if (storedData != null) {
    fakeDatabase = List<Map<String, dynamic>>.from(jsonDecode(storedData));
  }
}

/// Guardar la base de datos en SharedPreferences
Future<void> saveDatabase() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('users', jsonEncode(fakeDatabase));
}

/// Guardar usuario autenticado en SharedPreferences
Future<void> saveLoggedInUser(Map<String, dynamic> user) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('loggedInUser', jsonEncode(user));
}

/// Obtener usuario autenticado desde SharedPreferences
Future<Map<String, dynamic>?> getLoggedInUser() async {
  final prefs = await SharedPreferences.getInstance();
  final String? userData = prefs.getString('loggedInUser');

  if (userData != null) {
    return jsonDecode(userData);
  }
  return null;
}

/// Obtener y mostrar todos los datos almacenados en SharedPreferences
Future<void> showAllSharedPreferences() async {
  final prefs = await SharedPreferences.getInstance();
  final keys = prefs.getKeys();

  if (keys.isEmpty) {
    print("🔍 SharedPreferences está vacío.");
    return;
  }

  print("📂 Datos almacenados en SharedPreferences:");
  for (String key in keys) {
    final value = prefs.get(key);
    
    if (key == "users" || key == "loggedInUser") {
      // Si es JSON, intenta formatearlo para mejor legibilidad
      print("🔑 $key: ${jsonEncode(jsonDecode(value.toString()))}");
    } else {
      print("🔑 $key: $value");
    }
  }
}

/// Eliminar la lista de usuarios completa de SharedPreferences
Future<void> removeAllUsers() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('users'); // Elimina la clave 'users' de SharedPreferences
  print("✅ Lista de usuarios eliminada.");
}


