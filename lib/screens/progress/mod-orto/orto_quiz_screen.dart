import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:uapa_app/firebase/services/openai/api_openai.dart';
import 'package:uapa_app/screens/progress/mod-orto/ortografia_results_screen.dart';

class OrtografiaQuizScreen extends StatefulWidget {
  final int level;

  const OrtografiaQuizScreen({Key? key, required this.level}) : super(key: key);

  @override
  _OrtografiaQuizScreenState createState() => _OrtografiaQuizScreenState();
}

class _OrtografiaQuizScreenState extends State<OrtografiaQuizScreen> {
  List<Map<String, dynamic>> _questions = [];
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _isLoading = true;
  List<String> _userAnswers =
      []; // 🔹 Lista para guardar las respuestas del usuario

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  /// Cargar preguntas de OpenAI según el nivel
  Future<void> _loadQuestions() async {
    String response = await assistentIA(
      '/orthographyTest',
      widget.level.toString(),
    );

    try {
      response = response.trim();
      if (response.startsWith("```json")) {
        response = response.substring(7);
      }
      if (response.endsWith("```")) {
        response = response.substring(0, response.length - 3);
      }

      response = utf8.decode(response.runes.toList());
      final data = jsonDecode(response);
      setState(() {
        _questions = List<Map<String, dynamic>>.from(data["questions"]);
        _isLoading = false;
      });
    } catch (e) {
      print("❌ Error al cargar preguntas: $e");
    }
  }

  /// Verificar respuesta y avanzar
  void _answerQuestion(String selectedAnswer) {
    _userAnswers.add(selectedAnswer); // Agrega la respuesta del usuario
    if (_questions[_currentQuestionIndex]["correctAnswer"] == selectedAnswer) {
      _score += 1;
    }

    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    } else {
      _showResults();
    }
  }

  /// Mostrar resultados
  void _showResults() async {
    double finalScore = (_score / _questions.length) * 100;
    List<Map<String, dynamic>> incorrectAnswers = [];

    // Guardar respuestas incorrectas
    for (int i = 0; i < _questions.length; i++) {
      if (_questions[i]["correctAnswer"] != _userAnswers[i]) {
        incorrectAnswers.add({
          "question": _questions[i]["question"],
          "userAnswer": _userAnswers[i],
          "correctAnswer": _questions[i]["correctAnswer"],
        });
      }
    }

    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      String uid = user.uid;
      DocumentReference userRef = FirebaseFirestore.instance
          .collection('test_results')
          .doc(uid);

      await userRef.update({
        "ortografia_progress": FieldValue.increment(0.01),
        "completed_levels": FieldValue.arrayUnion([widget.level]),
      });
    }

    // 🚀 Redirigir a la nueva pantalla de resultados
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (_) => OrtografiaResultsScreen(
              level: widget.level,
              finalScore: finalScore,
              incorrectAnswers: incorrectAnswers,
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    double progressValue =
        (_currentQuestionIndex + 1) /
        (_questions.isNotEmpty ? _questions.length : 1);

    final currentQuestion = _questions[_currentQuestionIndex];

    return Scaffold(
      // Fondo con gradiente
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF07202A), Color(0xFF0B2833)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Encabezado
              Container(
                height: kToolbarHeight,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                color: const Color(0xFF07202A),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Nivel ${widget.level} - Evaluación",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Barra de progreso
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progressValue,
                    minHeight: 8,
                    backgroundColor: Colors.grey.shade800,
                    color: const Color(0xFFF9A825),
                  ),
                ),
              ),

              // Pregunta
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      Card(
                        color: Colors.white.withOpacity(0.1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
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
                            onPressed: () => _answerQuestion(option),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF9A825),
                              foregroundColor: Colors.black87,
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
