import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uapa_app/loaders/loading_animation.dart';
import 'package:uapa_app/firebase/services/openai/api_openai.dart';
import 'package:uapa_app/screens/progress/mod-reading/lectura_results.dart';

class LecturaQuizScreen extends StatefulWidget {
  final int level;

  const LecturaQuizScreen({Key? key, required this.level}) : super(key: key);

  @override
  _LecturaQuizScreenState createState() => _LecturaQuizScreenState();
}

class _LecturaQuizScreenState extends State<LecturaQuizScreen> {
  List<Map<String, dynamic>> _questions = [];
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _isLoading = true;
  Timer? _timer;
  int _timeLeft = 30;
  List<Map<String, dynamic>> _incorrectAnswers = [];

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  /// Carga las preguntas desde tu backend / API
  Future<void> _loadQuestions() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // Leer datos previos del usuario si lo deseas
      DocumentSnapshot<Map<String, dynamic>> userProgress =
          await FirebaseFirestore.instance
              .collection('test_results')
              .doc(user.uid)
              .get();

      List<String> excludedQuestions = [];
      if (userProgress.exists) {
        Map<String, dynamic>? data = userProgress.data();
        if (data != null && data.containsKey("excludedQuestions")) {
          excludedQuestions = List<String>.from(data["excludedQuestions"]);
        }
      }

      // Llamada a tu API de lectura
      String response = await assistentIA(
        '/readingExercise',
        widget.level.toString(),
        excludedQuestions,
      );

      // Validaciones mínimas
      if (response.isEmpty ||
          (!response.trim().startsWith("{") &&
              !response.trim().startsWith("["))) {
        print("Error: Respuesta de la API no válida o vacía");
        return;
      }

      Map<String, dynamic> jsonData = jsonDecode(response);
      if (!jsonData.containsKey("questions") ||
          jsonData["questions"] is! List) {
        print(
          "Error: El JSON no contiene 'questions' o no es una lista válida.",
        );
        return;
      }

      // Verificamos si el widget está montado antes de actualizar el estado
      if (mounted) {
        setState(() {
          _questions = List<Map<String, dynamic>>.from(jsonData["questions"]);
          _isLoading = false;
          _startTimer();
        });
      }
    } catch (e, stacktrace) {
      print("Error al cargar preguntas: $e");
      print(stacktrace);
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Inicia/Restablece el contador
  void _startTimer() {
    _timer?.cancel();
    _timeLeft = 30;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        _timer?.cancel();
        return;
      }
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        _nextQuestion(false);
      }
    });
  }

  /// Avanza a la siguiente pregunta
  // En el método _nextQuestion de LecturaQuizScreen
  void _nextQuestion(bool correct) {
    if (correct) {
      _score += 10; // Suma puntos
    } else {
      // Agregar la respuesta incorrecta a la lista
      _incorrectAnswers.add({
        'question': _questions[_currentQuestionIndex]['question'],
        'selectedAnswer': _questions[_currentQuestionIndex]['options']
            .firstWhere(
              (option) =>
                  option == _questions[_currentQuestionIndex]['selectedAnswer'],
              orElse: () => '',
            ),
        'correctAnswer': _questions[_currentQuestionIndex]['correctAnswer'],
      });
    }
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _startTimer(); // Reiniciar el timer en cada pregunta
      });
    } else {
      _endQuiz();
    }
  }

  /// Termina el quiz y guarda resultados
  Future<void> _endQuiz() async {
    _timer?.cancel();
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    double finalScore = (_score / (_questions.length * 10)) * 100;

    // Redirigir a la pantalla de resultados
    // En el método _endQuiz de LecturaQuizScreen
    String? action = await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => ResultadoLecturaScreen(
              level: widget.level,
              score: finalScore,
              incorrectAnswers: _incorrectAnswers,
            ),
      ),
    );

    // Si el usuario elige "Reintentar nivel", reiniciamos el quiz
    if (action == "retry") {
      setState(() {
        _score = 0;
        _currentQuestionIndex = 0;
        _isLoading = true;
      });
      _loadQuestions();
    } else {
      Navigator.pop(context, finalScore);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Si sigue cargando, mostramos la animación
    if (_isLoading) {
      return const LoadingAnimationScreen();
    }

    // Contenido principal con diseño elegante
    final currentQuestion = _questions[_currentQuestionIndex];

    return Scaffold(
      // AppBar con gradiente
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          "Nivel ${widget.level}",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF022B3A), Color(0xFF063B54)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 28, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        // Fondo con gradiente
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF022B3A), Color(0xFF063B54)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Barra de progreso y tiempo
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Column(
                  children: [
                    // Progreso según el índice de pregunta
                    LinearProgressIndicator(
                      value: (_currentQuestionIndex + 1) / _questions.length,
                      backgroundColor: Colors.grey[700],
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color.fromARGB(255, 245, 146, 16),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Info: pregunta actual / total, y tiempo restante
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Pregunta ${_currentQuestionIndex + 1}/${_questions.length}",
                          style: const TextStyle(
                            color: Color.fromARGB(115, 255, 255, 255),
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "⏳ $_timeLeft s",
                          style: TextStyle(
                            color:
                                _timeLeft <= 10
                                    ? Colors.redAccent
                                    : Colors.greenAccent,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 50),
              // Tarjeta con la pregunta
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Card(
                        color: Colors.white.withOpacity(0.1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 5,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            currentQuestion["question"],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Opciones
                      ...currentQuestion["options"].map<Widget>((option) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              bool isCorrect =
                                  (option == currentQuestion["correctAnswer"]);
                              _nextQuestion(isCorrect);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color.fromARGB(
                                255,
                                245,
                                146,
                                16,
                              ),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              option,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ],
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
