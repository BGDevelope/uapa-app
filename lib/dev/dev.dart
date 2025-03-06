import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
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
  List<String> _userAnswers = [];
  Timer? _timer;
  int _timeLeft = 30;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    String response = await assistentIA(
      '/orthographyTest',
      widget.level.toString(),
    );
    try {
      response = response.trim();
      if (response.startsWith("```json")) response = response.substring(7);
      if (response.endsWith("```"))
        response = response.substring(0, response.length - 3);
      response = utf8.decode(response.runes.toList());

      final data = jsonDecode(response);
      setState(() {
        _questions = List<Map<String, dynamic>>.from(data["questions"]);
        _isLoading = false;
        _startTimer();
      });
    } catch (e) {
      print("❌ Error al cargar preguntas: $e");
    }
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _timeLeft = 30);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft == 10) {
        _playWarningSound();
      }
      if (_timeLeft == 0) {
        timer.cancel();
        _stopWarningSound();
        _answerQuestion("Tiempo agotado");
      } else {
        setState(() => _timeLeft--);
      }
    });
  }

  /// **Reproduce el sonido de advertencia cuando el tiempo llega a 10**
  Future<void> _playWarningSound() async {
    try {
      await _audioPlayer.stop(); // Detiene cualquier sonido previo
      await _audioPlayer.play(AssetSource('sounds/warning.wav'));
    } catch (e) {
      print("🔊 Error al reproducir sonido: $e");
    }
  }

  /// **Detiene el sonido cuando se cambia de pregunta**
  Future<void> _stopWarningSound() async {
    try {
      await _audioPlayer.stop();
    } catch (e) {
      print("🔇 Error al detener sonido: $e");
    }
  }

  void _answerQuestion(String selectedAnswer) {
    _stopWarningSound(); // Detiene el sonido cuando cambia de pregunta
    _userAnswers.add(selectedAnswer);

    if (_questions[_currentQuestionIndex]["correctAnswer"] == selectedAnswer) {
      _score += 1;
    }

    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _startTimer();
      });
    } else {
      _showResults();
    }
  }

  void _showResults() async {
    _timer?.cancel();
    _stopWarningSound();

    double finalScore = (_score / _questions.length) * 100;
    List<Map<String, dynamic>> incorrectAnswers = [];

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
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose(); // Libera los recursos del reproductor
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final currentQuestion = _questions[_currentQuestionIndex];

    return Scaffold(
      appBar: AppBar(title: Text("Nivel ${widget.level}"), centerTitle: true),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                children: [
                  LinearProgressIndicator(
                    value: (_currentQuestionIndex + 1) / _questions.length,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Pregunta ${_currentQuestionIndex + 1}/${_questions.length}",
                      ),
                      Text(
                        "⏳ $_timeLeft s",
                        style: TextStyle(
                          color: _timeLeft <= 10 ? Colors.red : Colors.black,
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
                    Text(
                      currentQuestion["question"],
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ...currentQuestion["options"].map<Widget>((option) {
                      return ElevatedButton(
                        onPressed: () => _answerQuestion(option),
                        child: Text(option),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
