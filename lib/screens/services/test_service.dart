import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

class TestService {
  late final String baseUrl;

  TestService() {
    // Usa la dirección adecuada según la plataforma
    if (Platform.isAndroid) {
      baseUrl = "http://10.0.2.2:3000/test";
    } else if (Platform.isIOS) {
      baseUrl = "http://127.0.0.1:3000/test";
    } else {
      baseUrl = "http://localhost:3000/test";
    }
  }

  Future<Map<String, dynamic>?> submitTestResult({
    required int userId,
    required int score,
    required int totalQuestions,
    required String level,
  }) async {
    final url = Uri.parse(baseUrl);
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user_id': userId,
        'score': score,
        'total_questions': totalQuestions,
        'level': level,
      }),
    );
    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      print("Error al enviar el test: ${response.body}");
      return null;
    }
  }
}
