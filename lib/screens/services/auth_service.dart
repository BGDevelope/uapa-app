import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io'; // Importa para detectar la plataforma

class AuthService {
  late final String baseUrl;

  AuthService() {
    if (Platform.isAndroid) {
      baseUrl =
          "http://10.0.2.2:3000/auth"; // Android usa 10.0.2.2 para localhost
    } else if (Platform.isIOS) {
      baseUrl =
          "http://127.0.0.1:3000/auth"; // iOS usa 127.0.0.1 para localhost
    } else {
      baseUrl = "http://localhost:3000/auth"; // Para Web o Desktop
    }
  }

  Future<Map<String, dynamic>?> register(
    String name,
    String email,
    String password,
  ) async {
    final url = Uri.parse('$baseUrl/register');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      print("Error en registro: ${response.body}");
      return null;
    }
  }

  Future<Map<String, dynamic>?> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      print("Error en login: ${response.body}");
      return null;
    }
  }
}
