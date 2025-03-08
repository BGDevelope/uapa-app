import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uapa_app/loaders/loading_animation.dart';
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

  Future<void> _loadQuestions({int maxRetries = 3}) async {
    int attempts = 0;

    while (attempts < maxRetries) {
      try {
        User? user = FirebaseAuth.instance.currentUser;
        if (user == null) return;

        DocumentSnapshot<Map<String, dynamic>> testResults =
            await FirebaseFirestore.instance
                .collection('test_results')
                .doc(user.uid)
                .get();

        List<String> excludedQuestions = [];

        // Verificar si el campo existe antes de acceder
        if (testResults.exists &&
            testResults.data() != null &&
            testResults.data()!.containsKey("completed_levels")) {
          excludedQuestions = List<String>.from(
            testResults["completed_levels"].map((q) => q.toString()),
          );
        }

        // Solicitar preguntas evitando repeticiones
        String response = await assistentIA(
          '/orthographyTest',
          widget.level.toString(),
          excludedQuestions,
        );

        // Limpieza mínima de delimitadores de código
        response =
            response.replaceAll("```json", "").replaceAll("```", "").trim();
        print("🔍 Respuesta cruda de la API: $response");

        // Decodificar el JSON
        Map<String, dynamic> data = jsonDecode(response);
        if (data == null || data["questions"] == null) {
          throw Exception("El JSON no contiene 'questions' o es nulo.");
        }

        // Convertir la respuesta inicial en una lista con mapeo explícito
        List<Map<String, dynamic>> fetchedQuestions =
            (data["questions"] as List<dynamic>).map((q) {
              return {
                "question": q["question"].toString(),
                "options":
                    (q["options"] as List<dynamic>)
                        .map((o) => o.toString())
                        .toList(),
                "correctAnswer": q["correctAnswer"].toString(),
                "explanation": q["explanation"].toString(),
              };
            }).toList();

        // Si la IA genera menos de 15 preguntas, solicitar más
        while (fetchedQuestions.length < 15) {
          List<String> additionalExcluded =
              fetchedQuestions.map((q) => q["question"].toString()).toList();

          String extraResponse = await assistentIA(
            '/orthographyTest',
            widget.level.toString(),
            additionalExcluded,
          );

          // Limpieza de la respuesta extra
          extraResponse =
              extraResponse
                  .replaceAll("```json", "")
                  .replaceAll("```", "")
                  .trim();

          Map<String, dynamic> extraData = jsonDecode(extraResponse);
          if (extraData == null || extraData["questions"] == null) {
            throw Exception("El JSON extra no contiene 'questions' o es nulo.");
          }

          // Convertir extraData["questions"] con mapeo explícito
          List<Map<String, dynamic>> extraQuestions =
              (extraData["questions"] as List<dynamic>).map((q) {
                return {
                  "question": q["question"].toString(),
                  "options":
                      (q["options"] as List<dynamic>)
                          .map((o) => o.toString())
                          .toList(),
                  "correctAnswer": q["correctAnswer"].toString(),
                  "explanation": q["explanation"].toString(),
                };
              }).toList();

          fetchedQuestions.addAll(extraQuestions);
          if (fetchedQuestions.length >= 15) break;
        }

        // Limitar preguntas a 15
        if (fetchedQuestions.length > 15) {
          fetchedQuestions = fetchedQuestions.sublist(0, 15);
        }

        // Guardar las preguntas respondidas en Firebase
        await FirebaseFirestore.instance
            .collection('test_results')
            .doc(user.uid)
            .set({
              "completed_levels": FieldValue.arrayUnion(
                fetchedQuestions.map((q) => q["question"].toString()).toList(),
              ),
            }, SetOptions(merge: true));

        if (!mounted) return;
        setState(() {
          _questions = fetchedQuestions;
          _isLoading = false;
          _startTimer();
        });

        // Si todo salió bien, salimos del bucle de reintentos
        return;
      } catch (e) {
        attempts++;
        print(
          "❌ Error al cargar preguntas (intento $attempts/$maxRetries): $e",
        );

        if (attempts >= maxRetries) {
          if (!mounted) return;
          setState(() {
            _isLoading = false;
            // Aquí podrías asignar una variable de estado para mostrar un mensaje de error en pantalla
          });
          // Opcional: mostrar un diálogo o SnackBar al usuario informando del error
        } else {
          // Esperar un tiempo antes de reintentar (por ejemplo, 2 segundos)
          await Future.delayed(const Duration(seconds: 2));
        }
      }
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

  /// Reproduce el sonido de advertencia cuando el tiempo llega a 10
  Future<void> _playWarningSound() async {
    try {
      await _audioPlayer.stop(); // Detiene cualquier sonido previo
      await _audioPlayer.play(AssetSource('sounds/warning.wav'));
    } catch (e) {
      print("🔊 Error al reproducir sonido: $e");
    }
  }

  /// Detiene el sonido cuando se cambia de pregunta
  Future<void> _stopWarningSound() async {
    try {
      await _audioPlayer.stop();
    } catch (e) {
      print("🔇 Error al detener sonido: $e");
    }
  }

  void _answerQuestion(String selectedAnswer) {
    _stopWarningSound();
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
    double finalScore = (_score / _questions.length) * 100;
    int starsEarned = _calculateStars(finalScore);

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

      // 🔹 Obtener datos actuales para verificar las estrellas previas
      var userProgress = await userRef.get();
      Map<String, dynamic>? data = userProgress.data() as Map<String, dynamic>?;

      int previousStars = 0;
      if (data != null && data.containsKey("stars")) {
        previousStars = data["stars"][widget.level.toString()] ?? 0;
      }

      // 🔹 Solo actualizar si la nueva calificación supera la anterior
      if (starsEarned > previousStars) {
        await userRef.set({
          "completed_levels": FieldValue.arrayUnion([widget.level]),
          "stars": {widget.level.toString(): starsEarned},
          "ortografia_progress": widget.level / 100.0, // ✅ Guardar progreso
        }, SetOptions(merge: true));

        print("✅ Progreso actualizado a: ${widget.level / 100.0}");
        print("✅ Se actualizaron las estrellas a $starsEarned ⭐");
      } else {
        print(
          "🔸 No se actualizaron las estrellas, manteniendo las $previousStars ⭐",
        );
      }
    }

    // 🔹 Navegar a la pantalla de resultados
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

  /// 🔹 Calcula las estrellas obtenidas según la puntuación
  int _calculateStars(double score) {
    if (score >= 95) return 3; // ⭐⭐⭐
    if (score >= 80) return 2; // ⭐⭐
    if (score >= 70) return 1; // ⭐
    return 0; // ❌ No pasa
  }

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return LoadingAnimationScreen();
    }

    final currentQuestion = _questions[_currentQuestionIndex];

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
                      ...currentQuestion["options"].map<Widget>((option) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => _answerQuestion(option),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color.fromARGB(
                                255,
                                245,
                                146,
                                16,
                              ),
                              foregroundColor: const Color.fromARGB(
                                255,
                                255,
                                255,
                                255,
                              ),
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
