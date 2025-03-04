import 'dart:convert';
import 'package:http/http.dart' as http;

Future assistentIA(String command, String argument) async {
  const apiKey =
      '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';
  const apiUrl = 'https://api.openai.com/v1/chat/completions';

  final Map<String, dynamic> body = {
    "model": "gpt-3.5-turbo",
    "messages": [
      {
        "role": "system",
        "content":
            "Eres un asistente educativo especializado en ortografía y lectura.",
      },
      {"role": "user", "content": getPrompt(command, argument)},
    ],
    "temperature": 0.7,
  };

  try {
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final message = data['choices'][0]['message']['content'];
      return message;
    } else {
      print('Error: ${response.statusCode} - ${response.body}');
    }
  } catch (e) {
    print('Error en la solicitud: $e');
  }
}

String getPrompt(String command, String argument) {
  switch (command) {
    case '/orthographyTest':
      return '''
      Genera 15 preguntas para evaluar el nivel de ortografía de un usuario. 
      Usa el siguiente criterio de dificultad basado en el nivel:

      - Nivel 1: Errores ortográficos comunes y reglas básicas.
      - Nivel 2: Reglas de acentuación, tildes diacríticas y conjugaciones.
      - Nivel 3: Palabras homónimas, palabras con doble significado.
      - Nivel 4+: Reglas complejas, ortografía avanzada.

      Devuelve las preguntas en formato JSON con las siguientes llaves:

      questions: [
        {
          "question": "Pregunta de ortografía",
          "options": ["Opción 1", "Opción 2", "Opción 3"],
          "correctAnswer": "Opción correcta"
        },
        ...
      ]
      
      Usa este nivel de dificultad: $argument
      ''';
    case '/dictionary':
      return '''
      Actúa como un diccionario de español. Define la palabra "$argument", proporciona su categoría gramatical (sustantivo, verbo, adjetivo, etc.), un sinónimo y tres ejemplos de uso.
      
      Enviarás la respuesta en un Json con la siguiente estructura:
        Llaves:
          word: Palabra buscada,
          definition: El significado,
          category: Categoria gramatical,
          synonym: Sinonimos,
          examples: Ejemplos de uso
      ''';

    default:
      return 'Comando no reconocido.';
  }
}
