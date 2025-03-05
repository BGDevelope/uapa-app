import 'dart:convert';
import 'package:http/http.dart' as http;

Future assistentIA(
  String command,
  String argument,
  List<String> excludedQuestions,
) async {
  const apiKey =
      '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';
  const apiUrl = 'https://api.openai.com/v1/chat/completions';

  final Map<String, dynamic> body = {
    "model": "gpt-3.5-turbo",
    "messages": [
      {
        "role": "system",
        "content": "Eres un asistente educativo especializado en ortografía.",
      },
      {
        "role": "user",
        "content": getPrompt(command, argument, excludedQuestions),
      },
    ],
    "temperature": 0.7,
  };

  try {
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: {
        // Asegúrate de incluir charset=UTF-8 en los headers:
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $apiKey',
        // Opcionalmente:
        // 'Accept': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      // Lee la respuesta con bodyBytes y decodifica a UTF-8 explícitamente:
      final utf8Body = utf8.decode(response.bodyBytes);
      final data = jsonDecode(utf8Body);
      final message = data['choices'][0]['message']['content'];
      return message;
    } else {
      print('Error: ${response.statusCode} - ${response.body}');
    }
  } catch (e) {
    print('Error en la solicitud: $e');
  }
}

String getPrompt(
  String command,
  String argument,
  List<String> excludedQuestions,
) {
  switch (command) {
    case '/orthographyTest':
      return '''
      Genera 15 preguntas variadas para evaluar la ortografía de un usuario según su nivel de dificultad. 
      **NO REPITAS** preguntas de la siguiente lista: ${jsonEncode(excludedQuestions)}.
      
      **Criterios de dificultad por nivel:**
      - **Nivel 1 (Básico - Mejorado):**  
        - Identificación y corrección de errores ortográficos comunes.  
        - Diferenciación entre "b" y "v", "c" y "s", "g" y "j".  
        - Uso correcto de tildes básicas en palabras agudas, graves y esdrújulas.  
        📌 **Ejemplos de preguntas:**  
        - **¿Cuál de las siguientes palabras está escrita correctamente?** *(Hervir, Herbir, Ervir)*  
        - **¿Cuál es la regla de acentuación que justifica la tilde en "camión"?**  
        - **Completa la frase con la opción correcta:** *Ayer me (valla/vaya) al parque y me encontré con Juan.*  
        - **Elige la opción correcta:** *Este es el mejor (ejemplo/ejenplo) de escritura correcta.*  
        - **Reescribe el siguiente párrafo corrigiendo errores de b/v, c/s y tildes:** *(El avuelo se vajo del autobus con su bolza y se fue para la estasion.)*  

      - **Nivel 2 (Intermedio - Más desafiante):**  
        - Uso de tildes diacríticas en contextos ambiguos.  
        - Conjugación verbal en diferentes tiempos y modos.  
        - Uso de la "h" en palabras homófonas y derivadas.  
        - Identificación y clasificación de diptongos, triptongos y hiatos.  
        📌 **Ejemplos de preguntas:**  
        - **¿Cuál es la diferencia entre "tú" y "tu" en la siguiente oración?** *___ eres el responsable de entregar tu informe.*  
        - **Identifica el error en la siguiente conjugación verbal:** *Si tú vinieras ayer, te habría visto.*  
        - **Selecciona la opción con un diptongo:** *(País, Cuidado, Teatro)*  
        - **Explica por qué "hoy" y "huevo" llevan "h" al inicio.**  
        - **Corrige los errores ortográficos en el siguiente párrafo y justifica cada corrección.**  

      - **Nivel 3 (Avanzado):**  
        - Palabras homófonas y con doble significado.  
        - Uso avanzado de mayúsculas y puntuación.  
        - Redacción de frases con reglas ortográficas complejas.  

      - **Nivel 4+ (Experto):**  
        - Excepciones ortográficas y lingüísticas.  
        - Reglas avanzadas de escritura y estilística.  
        - Uso de palabras de vocabulario técnico y especializado.  

      **Formato de salida en JSON:**
      {
        "questions": [
          {
            "question": "¿Cuál es la forma correcta?",
            "options": ["Opción 1", "Opción 2", "Opción 3"],
            "correctAnswer": "Opción correcta",
            "explanation": "Explicación breve"
          }
        ]
      }

      **Nivel:** $argument
      
      Asegúrate de que las preguntas sean desafiantes pero comprensibles y que el formato JSON sea válido.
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
