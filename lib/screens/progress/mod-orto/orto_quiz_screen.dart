import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:uapa_app/firebase/services/openai/api_openai.dart';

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

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  /// 🔹 Cargar preguntas de OpenAI según el nivel
  Future<void> _loadQuestions() async {
    String response = await assistentIA(
      '/orthographyTest',
      widget.level.toString(),
    );

    print(
      "🔍 Respuesta de OpenAI: $response",
    ); // 🛠️ Agregar esto para depuración

    try {
      final data = jsonDecode(response);
      setState(() {
        _questions = List<Map<String, dynamic>>.from(data["questions"]);
        _isLoading = false;
      });
    } catch (e) {
      print("❌ Error al cargar preguntas: $e");
    }
  }

  /// 🔹 Verificar respuesta y avanzar a la siguiente pregunta
  void _answerQuestion(String selectedAnswer) {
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

  /// 🔹 Mostrar resultados y desbloquear nivel si el usuario aprueba
  void _showResults() {
    double finalScore = (_score / _questions.length) * 100;

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text("Resultados"),
            content: Text(
              "Tu puntuación final es: ${finalScore.toStringAsFixed(2)}%",
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context, finalScore);
                },
                child: const Text("Aceptar"),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    Map<String, dynamic> currentQuestion = _questions[_currentQuestionIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text("Nivel ${widget.level} - Evaluación"),
        backgroundColor: Colors.blueGrey[900],
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              currentQuestion["question"],
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ...currentQuestion["options"].map<Widget>((option) {
              return ElevatedButton(
                onPressed: () => _answerQuestion(option),
                child: Text(option),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
