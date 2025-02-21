import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// Lista de usuarios (se cargará desde almacenamiento local)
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
  prefs.setString('users', jsonEncode(fakeDatabase));
}
