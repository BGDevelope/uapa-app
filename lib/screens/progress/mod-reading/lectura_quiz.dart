import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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
  int _timeLeft = 30; // ⏳ Tiempo por pregunta
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
    _startTimer();
  }

  /// 🔹 Cargar preguntas según el nivel
  void _loadQuestions() {
    _questions = _getQuestionsForLevel(widget.level);
  }

  /// 🔹 Generar preguntas dinámicamente según el nivel
  List<Map<String, dynamic>> _getQuestionsForLevel(int level) {
    List<Map<String, dynamic>> questions = [
      {
        "question": "¿Cuál es la palabra correctamente escrita?",
        "options": ["Haber", "Aver", "Averr", "Haver"],
        "answer": "Haber",
      },
      {
        "question": "¿Qué signo de puntuación se usa para cerrar una oración?",
        "options": [".", ":", ";", ","],
        "answer": ".",
      },
      {
        "question": "¿Cuál es el sinónimo de 'feliz'?",
        "options": ["Triste", "Alegre", "Enojado", "Aburrido"],
        "answer": "Alegre",
      },
    ];
    return questions;
  }

  /// 🔹 Iniciar temporizador
  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
      } else {
        _nextQuestion(false);
      }
    });
  }

  /// 🔹 Verificar respuesta y avanzar
  void _nextQuestion(bool correct) {
    if (correct) {
      _score += 10;
    }

    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _timeLeft = 30;
      });
    } else {
      _endQuiz();
    }
  }

  /// 🔹 Finalizar quiz y guardar progreso
  void _endQuiz() {
    _timer?.cancel();
    _saveProgress();
  }

  /// 🔹 Guardar progreso en Firebase
  Future<void> _saveProgress() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    int stars = _calculateStars();
    DocumentReference userRef = FirebaseFirestore.instance
        .collection('test_results')
        .doc(user.uid);

    await userRef.set({
      "stars_lectura": {
        widget.level.toString(): stars,
      }, // Ahora es específico de lectura
      "completed_levels_lectura": FieldValue.arrayUnion([
        widget.level.toString(),
      ]), // Separa niveles de lectura
      "lectura_progress":
          widget.level / 100.0, // Mantiene el progreso solo de lectura
    }, SetOptions(merge: true));

    Navigator.pop(context, _score.toDouble());
  }

  /// 🔹 Calcular estrellas según el puntaje
  int _calculateStars() {
    if (_score >= 30) return 3;
    if (_score >= 20) return 2;
    if (_score >= 10) return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Nivel ${widget.level}")),
      body:
          _questions.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : Column(
                children: [
                  Text(
                    "Tiempo restante: $_timeLeft s",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    _questions[_currentQuestionIndex]["question"],
                    style: const TextStyle(fontSize: 20),
                  ),
                  ..._questions[_currentQuestionIndex]["options"].map((option) {
                    return ElevatedButton(
                      onPressed: () {
                        bool isCorrect =
                            option ==
                            _questions[_currentQuestionIndex]["answer"];
                        _nextQuestion(isCorrect);
                      },
                      child: Text(option),
                    );
                  }).toList(),
                ],
              ),
    );
  }
}
