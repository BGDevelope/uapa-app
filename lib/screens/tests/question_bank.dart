import 'dart:math';

final List<Map<String, dynamic>> questionBank = [
  {
    "question": "¿Cuál es la forma correcta?",
    "options": ["Hervir", "Herbir", "Hervír"],
    "correctIndex": 0,
  },
  {
    "question": "¿Cómo se escribe correctamente?",
    "options": ["Cazar", "Casar", "Cazár"],
    "correctIndex": 0,
  },
  {
    "question": "¿Cuál es la ortografía correcta?",
    "options": ["Desición", "Decisión", "Desicion"],
    "correctIndex": 1,
  },
  {
    "question": "¿Cuál de estas palabras lleva tilde?",
    "options": ["Raiz", "País", "Penson"],
    "correctIndex": 1,
  },
  {
    "question": "¿Cómo se escribe correctamente?",
    "options": ["Haber", "A ver", "Aber"],
    "correctIndex": 1,
  },
  {
    "question": "¿Cuál es la ortografía correcta?",
    "options": ["Examenes", "Exámenes", "Examenés"],
    "correctIndex": 1,
  },
  {
    "question": "¿Cuál de estas palabras es incorrecta?",
    "options": ["Embestir", "Invidente", "Ensimismado"],
    "correctIndex": 1,
  },
  {
    "question": "¿Cuál es la forma correcta?",
    "options": ["Hincapié", "Incapie", "Incapíe"],
    "correctIndex": 0,
  },
  {
    "question": "¿Cuál de estas palabras está escrita correctamente?",
    "options": ["Vaya", "Valla", "Balla"],
    "correctIndex": 0,
  },
  {
    "question": "¿Cómo se escribe correctamente?",
    "options": ["Avión", "Avion", "Ávion"],
    "correctIndex": 0,
  },

  {
    "question": "¿Cuál es la ortografía correcta?",
    "options": ["Hiato", "Yato", "Yatoo"],
    "correctIndex": 0,
  },
  {
    "question": "¿Cómo se escribe correctamente?",
    "options": ["Extraordinário", "Extraordinario", "Extraordináreo"],
    "correctIndex": 1,
  },
  {
    "question": "¿Cómo se escribe correctamente?",
    "options": ["Distinguir", "Distingír", "Destingir"],
    "correctIndex": 0,
  },
  {
    "question": "¿Cuál de estas palabras no existe?",
    "options": ["Aduana", "Adolecente", "Adolescente"],
    "correctIndex": 1,
  },
  {
    "question": "¿Cuál es la ortografía correcta?",
    "options": ["Huso", "Uso", "Uzo"],
    "correctIndex": 0,
  },
  {
    "question": "¿Cuál es la forma correcta?",
    "options": ["Conciencia", "Consciencia", "Conciencía"],
    "correctIndex": 1,
  },
  {
    "question": "¿Cuál es la ortografía correcta?",
    "options": ["Arrollar", "Arollar", "Arroyar"],
    "correctIndex": 0,
  },
  {
    "question": "¿Cuál es el uso correcto de la coma?",
    "options": [
      '"Hola Pedro ¿cómo estás?"',
      '"Hola, Pedro, ¿cómo estás?"',
      '"Hola, Pedro ¿cómo estás?"',
    ],
    "correctIndex": 1,
  },
  {
    "question": "¿Cuál es el sinónimo de 'Ínfimo'?",
    "options": ["Pequeño", "Mínimo", "Insignificante"],
    "correctIndex": 2,
  },
  {
    "question": "¿Qué palabra se escribe correctamente?",
    "options": ["Autómata", "Automata", "Autómáta"],
    "correctIndex": 0,
  },

  {
    "question": "¿Cuál es el uso correcto del punto y coma?",
    "options": [
      "Para separar elementos de una enumeración compleja",
      "Para indicar el final de una oración",
      "Para unir dos oraciones sin relación",
    ],
    "correctIndex": 0,
  },
  {
    "question": "¿Qué oración es correcta?",
    "options": ["Espero haber ido.", "Espero a ver ido.", "Espero aver ido."],
    "correctIndex": 0,
  },
  {
    "question": "¿Cuál es el significado de 'exacerbar'?",
    "options": ["Aliviar", "Aumentar", "Descender"],
    "correctIndex": 1,
  },
  {
    "question": "¿Cuál de estas palabras tiene un diptongo?",
    "options": ["Aéreo", "Cielo", "País"],
    "correctIndex": 1,
  },
  {
    "question": "¿Cuál es la forma correcta de escribir 'solo' según la RAE?",
    "options": ["Solo (sin tilde)", "Sólo", "Las dos son correctas"],
    "correctIndex": 2,
  },
  {
    "question": "¿Cuál es la diferencia entre 'por qué' y 'porque'?",
    "options": [
      "'Por qué' es interrogativo y 'porque' es una conjunción causal",
      "'Por qué' es exclamativo y 'porque' no existe",
      "'Porque' siempre lleva tilde",
    ],
    "correctIndex": 0,
  },
  {
    "question": "¿Cuál de estas palabras es un barbarismo?",
    "options": ["Monitor", "Sandwiche", "Ratón"],
    "correctIndex": 1,
  },
  {
    "question":
        "¿Cuál es el término correcto para describir 'el uso exagerado de palabras extranjeras en el idioma'?",
    "options": ["Neologismo", "Extranjerismo", "Préstamo lingüístico"],
    "correctIndex": 2,
  },
  {
    "question": "¿Cuál es la ortografía correcta?",
    "options": ["Diágnostico", "Diagnóstico", "Diagnostico"],
    "correctIndex": 1,
  },
  {
    "question": "¿Cuál de estas palabras se escribe con 'b'?",
    "options": ["Savido", "Beber", "Grave"],
    "correctIndex": 1,
  },
];

/// Función para obtener 20 preguntas aleatorias
List<Map<String, dynamic>> getRandomQuestions() {
  questionBank.shuffle(Random()); // Mezcla el banco de preguntas
  return questionBank.take(10).toList(); // Retorna 20 preguntas aleatorias
}
