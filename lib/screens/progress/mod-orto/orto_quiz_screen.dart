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
        while (fetchedQuestions.length < 5) {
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
          if (fetchedQuestions.length >= 5) break;
        }

        // Limitar preguntas a 15
        if (fetchedQuestions.length > 5) {
          fetchedQuestions = fetchedQuestions.sublist(0, 5);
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
          });
        } else {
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

  String? _selectedAnswer;

  void _answerQuestion(String selectedAnswer) {
    setState(() {
      _selectedAnswer = selectedAnswer;
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      _stopWarningSound();
      _userAnswers.add(selectedAnswer);

      if (_questions[_currentQuestionIndex]["correctAnswer"] ==
          selectedAnswer) {
        _score += 1;
      }

      if (_currentQuestionIndex < _questions.length - 1) {
        setState(() {
          _currentQuestionIndex++;
          _selectedAnswer = null;
          _startTimer();
        });
      } else {
        _showResults();
      }
    });
  }

  void _showResults() async {
    _timer?.cancel();
    double finalScore = (_score / _questions.length) * 100;
    int starsEarned = _calculateStars(finalScore);
    bool passedLevel = finalScore >= 70;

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

      var userProgress = await userRef.get();
      Map<String, dynamic>? data = userProgress.data() as Map<String, dynamic>?;

      int previousStars = 0;
      List<dynamic> completedLevels = [];
      if (data != null) {
        previousStars = data["stars"]?[widget.level.toString()] ?? 0;
        completedLevels = data["completed_levels"] ?? [];
      }

      if (passedLevel) {
        String currentLevel = data?["level"] ?? "básico";
        String updatedLevel;
        int totalCompletedLevels = completedLevels.length;

        switch (currentLevel.toLowerCase()) {
          case "intermedio":
            if (totalCompletedLevels >= 80) {
              updatedLevel = "experto";
            } else if (totalCompletedLevels >= 50) {
              updatedLevel = "avanzado";
            } else if (totalCompletedLevels >= 30) {
              updatedLevel = "intermedio superior";
            } else {
              updatedLevel = "intermedio";
            }
            break;

          case "avanzado":
            if (totalCompletedLevels >= 80) {
              updatedLevel = "experto superior";
            } else if (totalCompletedLevels >= 50) {
              updatedLevel = "experto";
            } else if (totalCompletedLevels >= 30) {
              updatedLevel = "avanzado superior";
            } else {
              updatedLevel = "avanzado";
            }
            break;

          default: // básico
            if (totalCompletedLevels >= 80) {
              updatedLevel = "experto";
            } else if (totalCompletedLevels >= 50) {
              updatedLevel = "avanzado";
            } else if (totalCompletedLevels >= 30) {
              updatedLevel = "intermedio";
            } else {
              updatedLevel = "básico";
            }
        }

        // Update Firebase if score improved or level changed
        if (starsEarned > previousStars ||
            (data != null && data["level"] != updatedLevel)) {
          Map<String, dynamic> updateData = {
            "completed_levels": FieldValue.arrayUnion([widget.level]),
            "stars": {widget.level.toString(): starsEarned},
            "ortografia_progress": widget.level / 100.0,
            "level": updatedLevel,
            "total_completed_levels": totalCompletedLevels + 1,
          };

          await userRef.set(updateData, SetOptions(merge: true));

          print("✅ Progreso actualizado a: ${widget.level / 100.0}");
          print("✅ Se actualizaron las estrellas a $starsEarned ⭐");
          print("✅ Nivel actualizado a: $updatedLevel");
          print("✅ Total de niveles completados: ${totalCompletedLevels + 1}");
        }
      } else {
        print("❌ No se actualizó el progreso porque no se pasó el nivel");
      }
    }

    // Navigate to results screen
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
      return const LoadingAnimationScreen();
    }

    final currentQuestion = _questions[_currentQuestionIndex];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.white,
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Text(
            "Nivel ${widget.level}",
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 20,
              letterSpacing: 1,
            ),
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF022B3A),
              const Color(0xFF063B54).withOpacity(0.95),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.15),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value:
                              (_currentQuestionIndex + 1) / _questions.length,
                          backgroundColor: Colors.white.withOpacity(0.1),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFFE0A307),
                          ),
                          minHeight: 10,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.15),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.quiz_outlined,
                                color: Colors.white,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "${_currentQuestionIndex + 1}/${_questions.length}",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color:
                                _timeLeft <= 10
                                    ? Colors.red.withOpacity(0.2)
                                    : Colors.green.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color:
                                  _timeLeft <= 10
                                      ? Colors.red.withOpacity(0.3)
                                      : Colors.green.withOpacity(0.3),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.timer_outlined,
                                color:
                                    _timeLeft <= 10
                                        ? Colors.redAccent
                                        : Colors.greenAccent,
                                size: 22,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "$_timeLeft s",
                                style: TextStyle(
                                  color:
                                      _timeLeft <= 10
                                          ? Colors.redAccent
                                          : Colors.greenAccent,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 24),
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.15),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Text(
                          currentQuestion["question"],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            height: 1.5,
                            letterSpacing: 0.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),

                      const SizedBox(height: 30),

                      ...currentQuestion["options"].map<Widget>((option) {
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(bottom: 16),
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => _answerQuestion(option),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  _selectedAnswer == option
                                      ? const Color(0xFF2ECC71)
                                      : const Color.fromARGB(255, 197, 146, 4),
                              padding: const EdgeInsets.symmetric(
                                vertical: 20,
                                horizontal: 24,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                                side: BorderSide(
                                  color:
                                      _selectedAnswer == option
                                          ? Colors.white.withOpacity(0.3)
                                          : Colors.white.withOpacity(0.15),
                                  width: 1.5,
                                ),
                              ),
                              elevation: _selectedAnswer == option ? 0 : 8,
                              shadowColor:
                                  _selectedAnswer == option
                                      ? Colors.transparent
                                      : const Color(
                                        0xFFE0A307,
                                      ).withOpacity(0.3),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    option,
                                    style: TextStyle(
                                      fontSize: 18,
                                      color: Colors.white,
                                      fontWeight:
                                          _selectedAnswer == option
                                              ? FontWeight.bold
                                              : FontWeight.w600,
                                      letterSpacing: 0.5,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                                if (_selectedAnswer == option) ...[
                                  const SizedBox(width: 12),
                                  const Icon(
                                    Icons.check_circle,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ],
                              ],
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
