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
        "content":
            "Eres un asistente educativo especializado en Lectura y ortografía.",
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
    Genera exactamente 15 preguntas en un formato JSON válido (ni más ni menos), sin texto adicional o delimitadores de código (no incluyas backticks).

    No repitas preguntas que coincidan con la siguiente lista: ${jsonEncode(excludedQuestions)}.

    **Formato obligatorio del JSON**:
    {
      "questions": [
        {
          "question": "Texto de la pregunta",
          "options": ["Opción 1", "Opción 2", "Opción 3"],
          "correctAnswer": "Una de las opciones anteriores",
          "explanation": "Explicación breve"
        },
        ...
      ]
    }

    **Requisitos de cada pregunta**:
    1. "question": la pregunta en español.
    2. "options": un arreglo con al menos 3 opciones de respuesta.
    3. "correctAnswer": debe coincidir exactamente con una de las opciones en "options".
    4. "explanation": justificación breve de por qué la respuesta es correcta.

    **Criterios de dificultad por nivel**:
    - Nivel 1 (Básico - Mejorado):
      - Identificación y corrección de errores ortográficos comunes.
      - Diferenciación entre "b" y "v", "c" y "s", "g" y "j".
      - Uso correcto de tildes básicas en palabras agudas, graves y esdrújulas.

    - Nivel 2 (Intermedio - Más desafiante):
      - Uso de tildes diacríticas en contextos ambiguos.
      - Conjugación verbal en diferentes tiempos y modos.
      - Uso de la "h" en palabras homófonas y derivadas.
      - Identificación y clasificación de diptongos, triptongos y hiatos.

    - Nivel 3 (Avanzado):
      - Palabras homófonas y con doble significado.
      - Uso avanzado de mayúsculas y puntuación.
      - Redacción de frases con reglas ortográficas complejas.

    - Nivel 4+ (Experto):
      - Excepciones ortográficas y lingüísticas.
      - Reglas avanzadas de escritura y estilística.
      - Uso de palabras de vocabulario técnico y especializado.

    **Nivel:** $argument

    Asegúrate de generar 15 preguntas que cumplan estrictamente el formato anterior y de que el JSON sea completamente válido.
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

    case '/challenge':
      return '''
     Genera 10 ejercicios avanzados relacionados con la ortografía y la comprensión lectora del idioma español.

      Los desafíos estarán en las siguientes categorías:

        4 ejercicios donde se envíe una definición de una palabra con 3 posibles respuestas.

        4 ejercicios donde se envíe una palabra con 3 posibles definiciones de la misma.

        2 ejercicios donde se envíe un pequeño párrafo con 3 posibles contextos.

      El formato debe llegar en un array de JSON con la siguiente estructura:

        [
          {
          "typeChallenge": "wordmeaning",
          "descripcion": "Selecciona la palabra que coincide con la definición dada.",
          "options": ["Opción 1", "Opción 2", "Opción 3"],
          "correctAnswer": "Opción correcta"
          },
          {
          "typeChallenge": "correctword",
          "descripcion": "Elige la definición correcta para la palabra presentada.",
          "options": ["Definición 1", "Definición 2", "Definición 3"],
          "correctAnswer": "Definición correcta"
          },
          {
          "typeChallenge": "textcontext",
          "descripcion": "Lee el párrafo y selecciona el contexto más apropiado.",
          "options": ["Contexto 1", "Contexto 2", "Contexto 3"],
          "correctAnswer": "Contexto correcto"
          }
        ]

      ¡Asegúrate de que las preguntas sean desafiantes y fomenten el aprendizaje profundo! 

      ''';
    case '/readingExercise':
      return '''
         Genera EXACTAMENTE 15 ejercicios de lectura en formato JSON válido (ni más ni menos).
        Si no generas exactamente 15 preguntas, la respuesta será considerada inválida.

        No repitas preguntas que coincidan con la siguiente lista: ${jsonEncode(excludedQuestions)}.

        **Formato obligatorio del JSON**:
        {
          "questions": [
            {
              "type": "comprehension",
              "text": "Texto para leer (párrafo corto)",
              "question": "Pregunta sobre el texto",
              "options": ["Opción 1", "Opción 2", "Opción 3"],
              "correctAnswer": "Una de las opciones anteriores",
              "explanation": "Explicación de por qué es la respuesta correcta"
            }
          ]
        }

        **IMPORTANTE:**
        - Debes generar EXACTAMENTE 15 preguntas
        - Cada pregunta debe seguir el formato especificado
        - El JSON debe ser completamente válido
        - Idioma de entrada: Español

        **Tipos de ejercicios a incluir**:
        - Identificación de idea principal
        - Comprensión de detalles específicos
        - Inferencia de significados
        - Identificación del propósito del autor
        - Análisis de estructura del texto
        - Vocabulario en contexto

        **Criterios por nivel**:
        - Básico: Textos cortos con vocabulario simple y preguntas directas
        - Intermedio: Textos más largos, vocabulario más variado, preguntas de inferencia
        - Avanzado: Textos complejos, vocabulario avanzado, análisis crítico

        **Instrucciones adicionales**:
        - Los textos deben ser variados (narrativos, informativos, descriptivos)
        - Adapta la dificultad al nivel: $argument
        - Asegura que cada pregunta tenga al menos 3 opciones
        - Las explicaciones deben ser claras y educativas
        - Evita textos o preguntas repetitivas

        **Nivel:** $argument
        ''';

    case '/audioExercise':
      return '''
        Genera un ejercicio de audio basado en el nivel "$argument".  
        Debes devolver un JSON con el siguiente formato:

        {
          "audioText": "Texto que el usuario debe escuchar",
          "audioUrl": "URL del archivo de audio",
          "question": "Pregunta sobre el audio",
          "options": ["Opción 1", "Opción 2", "Opción 3"],
          "correctAnswer": "Una de las opciones anteriores"
        }

        - Si no tienes una URL de audio real, proporciona solo el campo "audioText" y dejaremos que el TTS lo convierta en audio.
        - La pregunta debe estar relacionada con el contenido del audio.
        - Nivel de dificultad: $argument
      ''';
    case '/writingExercise':
      return '''
      Genera un ejercicio de escritura en JSON:
      {
        "sentence": "Completar: El ___ está en la mesa.",
        "correctAnswer": "libro"
      }
      ''';

    default:
      return 'Comando no reconocido.';
  }
}
