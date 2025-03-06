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
      Genera 15 preguntas variadas para evaluar la ortografía de un usuario según su nivel de dificultad. 
      Las preguntas deben abordar errores comunes y reglas ortográficas específicas.

      **Criterios de dificultad por nivel:**
      
      - **Nivel 1 (Básico):** Errores ortográficos frecuentes, uso correcto de "b" y "v", "c" y "s", tildes básicas.
      - **Nivel 2 (Intermedio):** Uso de tildes diacríticas, conjugación verbal, uso de la "h" y diptongos/triptongos.
      - **Nivel 3 (Avanzado):** Palabras homófonas, palabras con doble significado, uso de mayúsculas y puntuación.
      - **Nivel 4+ (Experto):** Reglas ortográficas avanzadas, excepciones lingüísticas, vocabulario complejo.

      **Formato de salida esperado en JSON:**
      
      {
        "questions": [
          {
            "question": "¿Cuál es la forma correcta?",
            "options": ["Opción 1", "Opción 2", "Opción 3"],
            "correctAnswer": "Opción correcta",
            "explanation": "Explicación breve de la respuesta correcta"
          },
          ...
        ]
      }

      **Nivel de dificultad solicitado:** $argument
      
      Asegúrate de que las preguntas sean desafiantes pero comprensibles y que el formato JSON sea válido.
      `;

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
