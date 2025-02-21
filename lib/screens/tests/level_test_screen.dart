import 'package:flutter/material.dart';
import 'package:uapa_app/screens/tests/question_bank.dart'; // Importamos el banco de preguntas
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lottie/lottie.dart';

class LevelTestScreen extends StatefulWidget {
  const LevelTestScreen({super.key});

  @override
  _LevelTestScreenState createState() => _LevelTestScreenState();
}

class _LevelTestScreenState extends State<LevelTestScreen> {
  int _score = 0;
  int _currentQuestion = 0;
  bool _isAnswered = false;
  final AudioPlayer _audioPlayer = AudioPlayer();

  late List<Map<String, dynamic>> _questions;

  @override
  void initState() {
    super.initState();
    _questions = getRandomQuestions(); // Obtiene 20 preguntas aleatorias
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
    if (_score <= 5) {
      level = 'Básico';
    } else if (_score <= 10) {
      level = 'Intermedio';
    } else {
      level = 'Avanzado';
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_score', _score);
    await prefs.setString('user_level', level);

    _showSummaryScreen(level);
  }

  void _showSummaryScreen(String level) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            title: const Text("¡Test Finalizado!", textAlign: TextAlign.center),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Lottie.asset(
                  'assets/animations/success.json',
                  width: 100,
                  height: 100,
                ),
                Text(
                  "Tu puntuación: $_score / ${_questions.length}",
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 10),
                Text(
                  "Tu nivel: $level",
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, '/home');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    "Ir a Inicio",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
    );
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
              Text(
                "Pregunta ${_currentQuestion + 1} de ${_questions.length}",
                style: const TextStyle(color: Colors.white70, fontSize: 18),
              ),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: (_currentQuestion + 1) / _questions.length,
                backgroundColor: Colors.white24,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
              ),
              const SizedBox(height: 30),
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
