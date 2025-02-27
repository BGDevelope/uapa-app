import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uapa_app/firebase/services/auth_service.dart';
import 'package:uapa_app/screens/tests/question_bank.dart';
import 'package:uapa_app/screens/tests/test_results_screen.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class LevelTestScreen extends StatefulWidget {
  const LevelTestScreen({Key? key}) : super(key: key);

  @override
  _LevelTestScreenState createState() => _LevelTestScreenState();
}

class _LevelTestScreenState extends State<LevelTestScreen>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService(); // 🔹 Instancia de AuthService
  final AudioPlayer _audioPlayer = AudioPlayer();

  int _score = 0;
  int _currentQuestion = 0;
  bool _isAnswered = false;
  late List<Map<String, dynamic>> _questions;

  // Animación de fondo
  late AnimationController _bgController;
  late Animation<Alignment> _bgAnimation;

  Timer? _timer;
  int _timeLeft = 10;
  final int _maxTime = 10;
  bool _hasWarned = false;

  @override
  void initState() {
    super.initState();
    _questions = getRandomQuestions(); // 🔹 Obtener preguntas aleatorias
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    _bgAnimation = Tween<Alignment>(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).animate(CurvedAnimation(parent: _bgController, curve: Curves.easeInOut));
    _bgController.repeat(reverse: true);

    _startTimer();
  }

  @override
  void dispose() {
    _bgController.dispose();
    _audioPlayer.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _playSound(bool isCorrect) async {
    String assetPath =
        isCorrect ? "sounds/correct.mp3" : "sounds/incorrect.mp3";
    await _audioPlayer.play(AssetSource(assetPath));
  }

  void _playWarningSound() async {
    await _audioPlayer.play(AssetSource("sounds/warning.wav"));
  }

  void _startTimer() {
    setState(() {
      _timeLeft = _maxTime;
      _hasWarned = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
        if (_timeLeft == 5 && !_hasWarned) {
          _hasWarned = true;
          _playWarningSound();
        }
      } else {
        _timer?.cancel();
        _answerQuestion(-1);
      }
    });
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

    _timer?.cancel();

    Future.delayed(const Duration(seconds: 1), () {
      if (_currentQuestion < _questions.length - 1) {
        setState(() {
          _currentQuestion++;
          _isAnswered = false;
        });
        _startTimer();
      } else {
        _showFinalScore();
      }
    });
  }

  /// 🔹 **Guardar el nivel en Firestore y redirigir**
  void _showFinalScore() async {
    String level;
    if (_score <= 2) {
      level = 'Básico';
    } else if (_score <= 4) {
      level = 'Intermedio';
    } else {
      level = 'Avanzado';
    }

    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      String uid = user.uid;
      String name =
          user.displayName ?? "Usuario"; // 🔹 Obtener nombre del usuario

      // 🔹 Si `displayName` está vacío, obtenerlo de Firestore
      if (name == "Usuario") {
        DocumentSnapshot userDoc =
            await FirebaseFirestore.instance.collection('users').doc(uid).get();
        if (userDoc.exists) {
          name = userDoc.get('name') ?? "Usuario";
        }
      }

      // 🔹 Guardar en Firestore
      await FirebaseFirestore.instance.collection('test_results').doc(uid).set({
        "uid": uid,
        "name": name, // 🔹 Guardar nombre
        "score": _score,
        "totalQuestions": _questions.length,
        "level": level,
        "timestamp": Timestamp.now(),
      });

      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        "userLevel": level,
        "hasCompletedTest": true,
      });

      // 🔹 Ir a resultados
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/test-results');
      }
    }
  }

  Widget buildTimer() {
    double percent = _timeLeft / _maxTime;
    return CircularPercentIndicator(
      radius: 60.0,
      lineWidth: 8.0,
      percent: percent,
      center: Text(
        "$_timeLeft s",
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      progressColor: Colors.redAccent,
      backgroundColor: Colors.white24,
      circularStrokeCap: CircularStrokeCap.round,
      animation: true,
      animateFromLastPercent: true,
      animationDuration: 500,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _bgAnimation,
        builder: (context, child) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: _bgAnimation.value,
                end: Alignment.bottomLeft,
                colors: const [Color(0xFF061A40), Color(0xFF000814)],
              ),
            ),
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
                      buildTimer(),
                      const SizedBox(height: 20),
                      Text(
                        "Pregunta ${_currentQuestion + 1} de ${_questions.length}",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: 200,
                        child: LinearProgressIndicator(
                          value: (_currentQuestion + 1) / _questions.length,
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFFFFC300),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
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
