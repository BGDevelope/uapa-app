import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:uapa_app/screens/archive/database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uapa_app/screens/login_screen.dart';
import 'package:uapa_app/screens/tests/test_results_screen.dart';
import 'package:uapa_app/screens/tests/question_bank.dart';

class LevelTestScreen extends StatefulWidget {
  const LevelTestScreen({Key? key}) : super(key: key);

  @override
  _LevelTestScreenState createState() => _LevelTestScreenState();
}

class _LevelTestScreenState extends State<LevelTestScreen>
    with SingleTickerProviderStateMixin {
  int _score = 0;
  int _currentQuestion = 0;
  bool _isAnswered = false;
  late List<Map<String, dynamic>> _questions;

  final AudioPlayer _audioPlayer = AudioPlayer();

  // Controlador y animación para el fondo dinámico.
  late AnimationController _bgController;
  late Animation<Alignment> _bgAnimation;

  @override
  void initState() {
    super.initState();

    // 1. Inicializar las preguntas aleatorias
    _questions = getRandomQuestions();

    // 2. Marcar el test como "en progreso"
    _setTestInProgress();

    // 3. Inicializar la animación del fondo
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    // Cambia Alignment.topLeft a otros valores si deseas otro efecto.
    _bgAnimation = Tween<Alignment>(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).animate(CurvedAnimation(parent: _bgController, curve: Curves.easeInOut));

    // Repetir la animación de ida y vuelta
    _bgController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _setTestInProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('test_in_progress', true);
  }

  void _playSound(bool isCorrect) async {
    String assetPath =
        isCorrect ? "sounds/correct.mp3" : "sounds/incorrect.mp3";
    await _audioPlayer.play(AssetSource(assetPath));
  }

  void _answerQuestion(int selectedIndex) {
    if (_isAnswered) return;

    bool isCorrect =
        selectedIndex == _questions[_currentQuestion]['correctIndex'];
    _playSound(isCorrect);

    setState(() {
      _isAnswered = true;
      if (isCorrect) _score++;
    });

    // Esperar 1 segundo para mostrar visualmente si es correcto/incorrecto
    Future.delayed(const Duration(seconds: 1), () {
      if (_currentQuestion < _questions.length - 1) {
        setState(() {
          _currentQuestion++;
          _isAnswered = false;
        });
      } else {
        _showFinalScore();
      }
    });
  }

  void _showFinalScore() async {
    String level;
    if (_score <= 2) {
      level = 'Básico';
    } else if (_score <= 4) {
      level = 'Intermedio';
    } else {
      level = 'Avanzado';
    }

    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic>? user = await getLoggedInUser();
    if (user != null) {
      // Actualiza el registro del usuario en fakeDatabase con los resultados del test.
      int index = fakeDatabase.indexWhere(
        (element) => element['email'] == user['email'],
      );
      if (index != -1) {
        fakeDatabase[index]['score'] = _score;
        fakeDatabase[index]['totalQuestions'] = _questions.length;
        fakeDatabase[index]['level'] = level;
        // Guardamos el timestamp actual para desempate (los tests más recientes tienen mayor valor).
        fakeDatabase[index]['timestamp'] =
            DateTime.now().millisecondsSinceEpoch;
        await saveDatabase();
      }

      String key = testCompletedKey(user['email']);
      await prefs.setBool(key, true);
    }

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (context) => TestResultsScreen(
                score: _score,
                totalQuestions: _questions.length,
                level: level,
                userName: user?['name'] ?? 'Usuario',
              ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Usamos AnimatedBuilder para reconstruir el fondo con cada tick de la animación
      body: AnimatedBuilder(
        animation: _bgAnimation,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              // Gradiente animado
              gradient: LinearGradient(
                begin: _bgAnimation.value,
                end: Alignment.bottomLeft,
                // Cambia end: Alignment.bottomLeft por otro alignment
                // si deseas ajustar la dirección del degradado.
                colors: const [Color(0xFF061A40), Color(0xFF000814)],
              ),
            ),
            // Colocamos el contenido centrado vertical y horizontalmente
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Texto de "Pregunta X de Y"
                      Text(
                        "Pregunta ${_currentQuestion + 1} de ${_questions.length}",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Barra de progreso
                      SizedBox(
                        width: 200, // Ajusta el ancho si prefieres
                        child: LinearProgressIndicator(
                          value: (_currentQuestion + 1) / _questions.length,
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFFFFC300),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Contenedor para la pregunta
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(255, 235, 182, 8),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(2, 4),
                            ),
                          ],
                        ),
                        child: Text(
                          _questions[_currentQuestion]['question'],
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Botones para las opciones
                      ...List.generate(
                        _questions[_currentQuestion]['options'].length,
                        (index) {
                          bool isCorrectIndex =
                              index ==
                              _questions[_currentQuestion]['correctIndex'];

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.only(bottom: 10),
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () => _answerQuestion(index),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                backgroundColor:
                                    _isAnswered
                                        ? (isCorrectIndex
                                            ? Colors.green
                                            : Colors.red)
                                        : const Color(0xFF1B263B),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 6,
                              ),
                              child: Text(
                                _questions[_currentQuestion]['options'][index],
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
