import 'package:flutter/material.dart';
import 'package:uapa_app/screens/archive/database.dart'; // Importamos la base de datos

class LevelTestScreen extends StatefulWidget {
  const LevelTestScreen({super.key});

  @override
  _LevelTestScreenState createState() => _LevelTestScreenState();
}

class _LevelTestScreenState extends State<LevelTestScreen> {
  int _score = 0; // Puntuación del usuario
  int _currentQuestion = 0; // Índice de la pregunta actual
  bool _isAnswered = false;

  final List<Map<String, dynamic>> _questions = [
    // Preguntas fáciles
    {
      'question': '¿Cuál es la palabra correctamente escrita?',
      'options': ['Halla', 'Haya', 'Aya'],
      'correctIndex': 1,
    },
    {
      'question': '¿Cuál es la ortografía correcta?',
      'options': ['Bicicreta', 'Bicicleta', 'Vicisleta'],
      'correctIndex': 1,
    },
    {
      'question': '¿Qué opción es correcta?',
      'options': ['Expresión', 'Esxpresión', 'Expreción'],
      'correctIndex': 0,
    },
    {
      'question': '¿Cómo se escribe correctamente?',
      'options': ['Jirafa', 'Girafa', 'Xirafa'],
      'correctIndex': 0,
    },

    // Preguntas intermedias
    {
      'question': '¿Cómo se escribe la palabra correcta?',
      'options': ['Dificil', 'Difícil', 'Dificíl'],
      'correctIndex': 1,
    },
    {
      'question': '¿Cuál es el sinónimo de "Hermoso"?',
      'options': ['Feo', 'Bello', 'Pálido'],
      'correctIndex': 1,
    },
    {
      'question': '¿Qué palabra está bien escrita?',
      'options': ['Exelente', 'Excelente', 'Ecsalente'],
      'correctIndex': 1,
    },
    {
      'question': '¿Cómo se escribe correctamente?',
      'options': ['Hervir', 'Herbir', 'Hervír'],
      'correctIndex': 0,
    },

    // Preguntas difíciles
    {
      'question': '¿Cómo se escribe correctamente?',
      'options': ['Hacer', 'Aser', 'Haser'],
      'correctIndex': 0,
    },
    {
      'question': '¿Cuál es el significado de "Ininteligible"?',
      'options': ['Claro', 'Complicado', 'Indescifrable'],
      'correctIndex': 2,
    },
    {
      'question': '¿Cuál es la forma correcta?',
      'options': ['Adolescente', 'Adolecente', 'Adolezente'],
      'correctIndex': 0,
    },
    {
      'question': '¿Cuál es la ortografía correcta?',
      'options': ['Inhóspito', 'Inospito', 'Inhospito'],
      'correctIndex': 0,
    },
  ];

  void _answerQuestion(int selectedIndex) {
    if (_isAnswered) return; // Evita que el usuario seleccione más de una vez

    setState(() {
      _isAnswered = true;
      if (selectedIndex == _questions[_currentQuestion]['correctIndex']) {
        _score++;
      }
    });

    Future.delayed(const Duration(seconds: 1), () {
      if (_currentQuestion < _questions.length - 1) {
        setState(() {
          _currentQuestion++;
          _isAnswered = false;
        });
      } else {
        _calculateLevel();
      }
    });
  }

  void _calculateLevel() {
    String level;
    if (_score <= 5) {
      level = 'Básico';
    } else if (_score <= 10) {
      level = 'Intermedio';
    } else {
      level = 'Avanzado';
    }

    final userIndex = fakeDatabase.indexWhere(
      (user) => user['isFirstTime'] == true,
    );
    if (userIndex != -1) {
      fakeDatabase[userIndex]['userLevel'] = level;
      fakeDatabase[userIndex]['isFirstTime'] = false;
    }

    saveDatabase();

    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 6, 59, 84),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Indicador de progreso
              Text(
                "Pregunta ${_currentQuestion + 1} de ${_questions.length}",
                style: const TextStyle(color: Colors.white70, fontSize: 18),
              ),
              const SizedBox(height: 10),

              // Barra de progreso
              LinearProgressIndicator(
                value: (_currentQuestion + 1) / _questions.length,
                backgroundColor: Colors.white24,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
              ),
              const SizedBox(height: 30),

              // Pregunta actual
              Card(
                color: const Color.fromARGB(255, 224, 163, 7),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    _questions[_currentQuestion]['question'],
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Opciones de respuesta
              ...List.generate(
                _questions[_currentQuestion]['options'].length,
                (index) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _answerQuestion(index),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor:
                          _isAnswered
                              ? (index ==
                                      _questions[_currentQuestion]['correctIndex']
                                  ? Colors.green
                                  : Colors.red)
                              : Colors.blueGrey,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      _questions[_currentQuestion]['options'][index],
                      style: const TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
