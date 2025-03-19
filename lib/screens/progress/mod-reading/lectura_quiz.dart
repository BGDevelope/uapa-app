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
  int _timeLeft = 120; // 2 minutos
  List<Map<String, dynamic>> _incorrectAnswers = [];
  TextEditingController _writingController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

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

      String response = await assistentIA(
        '/readingExercise',
        widget.level.toString(),
        excludedQuestions,
      );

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

      // Validar cada pregunta antes de agregarla a la lista
      List<Map<String, dynamic>> validQuestions = [];
      for (var question in jsonData["questions"]) {
        if (question is Map<String, dynamic> &&
            question.containsKey("type") &&
            question.containsKey("question") &&
            question["question"] is String &&
            question["question"].isNotEmpty) {
          // Validar opciones para preguntas de selección
          if (question["type"] == "selection" &&
              (!question.containsKey("options") ||
                  question["options"] is! List ||
                  question["options"].length < 3)) {
            print("Pregunta de selección inválida: $question");
            continue;
          }

          // Validar respuesta correcta
          if (!question.containsKey("correctAnswer") ||
              question["correctAnswer"] == null) {
            print("Pregunta sin respuesta correcta: $question");
            continue;
          }

          validQuestions.add(question);
        } else {
          print("Pregunta inválida o vacía: $question");
        }
      }

      if (mounted) {
        setState(() {
          _questions = validQuestions;
          _isLoading = false;
          if (_questions.isNotEmpty) {
            _startTimer();
          } else {
            print("No hay preguntas válidas para mostrar.");
          }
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

  void _startTimer() {
    _timer?.cancel();

    // Establecer el tiempo inicial según el tipo de pregunta
    _timeLeft =
        _questions[_currentQuestionIndex]["type"] == "writing" ? 120 : 30;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        _timer?.cancel();
        return;
      }
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        _nextQuestion(false); // Si el tiempo se acaba, se considera incorrecta
      }
    });
  }

  void _nextQuestion(bool correct) {
    if (correct) {
      _score += 10;
    } else {
      _incorrectAnswers.add({
        'question': _questions[_currentQuestionIndex]['question'],
        'selectedAnswer':
            _questions[_currentQuestionIndex]['type'] == "writing"
                ? _writingController.text
                : _questions[_currentQuestionIndex]['selectedAnswer'],
        'correctAnswer': _questions[_currentQuestionIndex]['correctAnswer'],
        'explanation': _questions[_currentQuestionIndex]['explanation'],
      });
    }
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _writingController.clear(); // Limpiar el campo de escritura
        _startTimer(); // Reiniciar el temporizador con el tiempo adecuado
      });
    } else {
      _endQuiz();
    }
  }

  Future<void> _endQuiz() async {
    _timer?.cancel();
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    double finalScore = (_score / (_questions.length * 10)) * 100;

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
    _writingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const LoadingAnimationScreen();
    }

    final currentQuestion = _questions[_currentQuestionIndex];

    // Verificar si la pregunta es válida
    if (currentQuestion["question"] == null ||
        currentQuestion["question"].isEmpty) {
      return Scaffold(
        body: Center(
          child: Text(
            "La pregunta actual no es válida.",
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
        ),
      );
    }

    return Scaffold(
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
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
                child: Column(
                  children: [
                    LinearProgressIndicator(
                      value: (_currentQuestionIndex + 1) / _questions.length,
                      backgroundColor: Colors.grey[700],
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color.fromARGB(255, 245, 146, 16),
                      ),
                    ),
                    const SizedBox(height: 10),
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

                      // Manejo de preguntas de tipo "comprehension"
                      if (currentQuestion["type"] == "comprehension")
                        Column(
                          children: [
                            Text(
                              currentQuestion["text"],
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                              ),
                            ),
                            SizedBox(height: 20),
                            ...(currentQuestion["questions"] as List<dynamic>)
                                .map((q) {
                                  return Column(
                                    children: [
                                      Text(
                                        q["question"],
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                        ),
                                      ),
                                      SizedBox(height: 10),
                                      ...(q["options"] as List<dynamic>).map((
                                        option,
                                      ) {
                                        return ElevatedButton(
                                          onPressed: () {
                                            bool isCorrect =
                                                option == q["correctAnswer"];
                                            _nextQuestion(isCorrect);
                                          },
                                          child: Text(option.toString()),
                                        );
                                      }).toList(),
                                    ],
                                  );
                                })
                                .toList(),
                          ],
                        ),

                      // Manejo de preguntas de tipo "writing"
                      if (currentQuestion["type"] == "writing")
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: TextField(
                            controller: _writingController,
                            maxLines: 5,
                            decoration: InputDecoration(
                              hintText: "Escribe la corrección aquí...",
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              filled: true,
                              fillColor: Colors.white.withOpacity(0.1),
                            ),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),

                      // Manejo de preguntas de tipo "selection"
                      if (currentQuestion["type"] == "selection" &&
                          currentQuestion["options"] is List)
                        Column(
                          children:
                              (currentQuestion["options"] as List<dynamic>)
                                  .map(
                                    (option) => Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8.0,
                                      ),
                                      child: ElevatedButton(
                                        onPressed: () {
                                          bool isCorrect =
                                              option ==
                                              currentQuestion["correctAnswer"];
                                          _nextQuestion(isCorrect);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color.fromARGB(
                                            255,
                                            245,
                                            146,
                                            16,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 14,
                                            horizontal: 30,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          option.toString(),
                                          style: const TextStyle(
                                            fontSize: 18,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                        ),

                      const SizedBox(height: 24),

                      // Botón para enviar respuestas de tipo "writing"
                      if (currentQuestion["type"] == "writing")
                        ElevatedButton(
                          onPressed: () {
                            bool isCorrect =
                                _writingController.text.trim() ==
                                currentQuestion["correctAnswer"];
                            _nextQuestion(isCorrect);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(
                              255,
                              245,
                              146,
                              16,
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                              horizontal: 30,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            "Enviar",
                            style: TextStyle(fontSize: 18, color: Colors.white),
                          ),
                        ),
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
