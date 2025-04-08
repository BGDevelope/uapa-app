import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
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
  // Add this new state variable at the top with other state variables
  String? _selectedAnswer;
  List<Map<String, dynamic>> _questions = [];
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _isLoading = true;
  Timer? _timer;
  int _timeLeft = 120; // 2 minutos
  List<Map<String, dynamic>> _incorrectAnswers = [];
  TextEditingController _writingController = TextEditingController();

  int _retryAttempts = 0;
  final int maxRetries = 3;

  final AudioPlayer _audioPlayer = AudioPlayer();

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

      // Clean and validate response
      response = response.trim();
      print("Raw API response: $response");
      // Remove any markdown code block indicators
      if (response.startsWith("```json")) {
        response =
            response.replaceAll("```json", "").replaceAll("```", "").trim();
      }

      // Validate JSON format
      if (response.isEmpty) {
        throw Exception("Empty API response");
      }

      try {
        Map<String, dynamic> jsonData = jsonDecode(response);
        if (!jsonData.containsKey("questions") ||
            jsonData["questions"] is! List) {
          throw Exception("Invalid questions format");
        }

        List<Map<String, dynamic>> validQuestions = [];
        for (var question in jsonData["questions"]) {
          if (_isValidQuestion(question)) {
            validQuestions.add(question);
            // Stop adding questions once we reach 15
            if (validQuestions.length == 15) break;
          }
        }

        // Add validation for exactly 15 questions
        if (validQuestions.length < 15) {
          throw Exception(
            "Insufficient valid questions. Expected 15, got ${validQuestions.length}",
          );
        }

        if (validQuestions.isEmpty) {
          throw Exception("No valid questions found");
        }

        if (mounted) {
          setState(() {
            _questions = validQuestions;
            _isLoading = false;
            _retryAttempts = 0; // Reset retry counter on success
            if (_questions.isNotEmpty) {
              _startTimer();
            }
          });
        }
      } catch (e) {
        print("JSON Parse Error: $e");
        print("Problematic Response: $response");
        throw Exception("Failed to parse API response");
      }
    } catch (e, stacktrace) {
      print("Error loading questions: $e");
      print(stacktrace);

      if (_retryAttempts < maxRetries && mounted) {
        _retryAttempts++;
        print("Retrying... Attempt $_retryAttempts of $maxRetries");

        // Show retry message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Reintentando cargar preguntas... (Intento $_retryAttempts)',
            ),
            duration: const Duration(seconds: 2),
          ),
        );

        // Wait a bit before retrying
        await Future.delayed(const Duration(seconds: 2));
        await _loadQuestions(); // Recursive retry
      } else if (mounted) {
        setState(() {
          _isLoading = false;
        });

        // Show error message and retry button
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Error al cargar preguntas'),
              content: const Text('¿Deseas intentar nuevamente?'),
              actions: <Widget>[
                TextButton(
                  child: const Text('Reintentar'),
                  onPressed: () {
                    Navigator.of(context).pop();
                    setState(() {
                      _isLoading = true;
                      _retryAttempts = 0;
                    });
                    _loadQuestions();
                  },
                ),
                TextButton(
                  child: const Text('Cancelar'),
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop(); // Return to previous screen
                  },
                ),
              ],
            );
          },
        );
      }
    }
  }

  bool _isValidQuestion(Map<String, dynamic> question) {
    if (question is! Map<String, dynamic> ||
        !question.containsKey("type") ||
        !question.containsKey("question") ||
        question["question"] is! String ||
        question["question"].isEmpty) {
      return false;
    }

    if (question["type"] == "comprehension") {
      return question.containsKey("text") &&
          question.containsKey("options") &&
          question["options"] is List &&
          question["options"].length >= 3 &&
          question.containsKey("correctAnswer");
    }

    return question.containsKey("correctAnswer") &&
        question["correctAnswer"] != null;
  }

  Future<void> _playWarningSound() async {
    await _audioPlayer.play(AssetSource('sounds/times.mp3'));
  }

  Future<void> _stopWarningSound() async {
    await _audioPlayer.stop();
  }

  void _startTimer() {
    _timer?.cancel();
    _timeLeft =
        _questions[_currentQuestionIndex]["type"] == "writing" ? 120 : 60;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        _stopWarningSound();
        return;
      }

      setState(() {
        if (_timeLeft > 0) {
          _timeLeft--;
          if (_timeLeft == 10) {
            _playWarningSound();
          }
        } else {
          _stopWarningSound();
          timer.cancel();
          _nextQuestion(false);
        }
      });
    });
  }

  void _nextQuestion(bool correct, [String? selectedAnswer]) {
    if (!mounted) return;

    _stopWarningSound();
    _timer?.cancel();

    Map<String, dynamic> currentQuestion = _questions[_currentQuestionIndex];

    if (correct) {
      _score += 10;
    } else {
      _incorrectAnswers.add({
        'question': currentQuestion['question'],
        'selectedAnswer': selectedAnswer ?? 'Sin respuesta (Tiempo agotado)',
        'correctAnswer': currentQuestion['correctAnswer'],
        'explanation': currentQuestion['explanation'] ?? '',
      });
    }

    if (_currentQuestionIndex < _questions.length - 1) {
      if (mounted) {
        setState(() {
          _currentQuestionIndex++;
          _writingController.clear();
          _startTimer();
        });
      }
    } else {
      _endQuiz();
    }
  }

  Future<void> _endQuiz() async {
    _timer?.cancel();
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    double finalScore = (_score / (_questions.length * 10)) * 100;
    bool passed = finalScore >= 70;
    int currentStars = _calculateStars(finalScore);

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
        _incorrectAnswers.clear();
      });
      _loadQuestions();
    } else {
      try {
        DocumentSnapshot<Map<String, dynamic>> userDoc =
            await FirebaseFirestore.instance
                .collection('test_results')
                .doc(user.uid)
                .get();

        // Get previous stars and score
        int previousStars = 0;
        double previousScore = 0.0;

        if (userDoc.exists && userDoc.data() != null) {
          Map<String, dynamic>? readingProgress =
              userDoc.data()!['reading_progress']?['level_${widget.level}'];
          if (readingProgress != null) {
            previousStars = readingProgress['stars'] ?? 0;
            previousScore = readingProgress['score']?.toDouble() ?? 0.0;
          }
        }

        // Only update if current score is better or if we got more stars
        if (finalScore > previousScore || currentStars > previousStars) {
          int starsToSave =
              currentStars > previousStars ? currentStars : previousStars;

          Map<String, dynamic> updateData = {
            'reading_progress': {
              'level_${widget.level}': {
                'completed': passed, // Only mark as completed if passed
                'score':
                    finalScore > previousScore ? finalScore : previousScore,
                'stars': starsToSave,
                'timestamp': FieldValue.serverTimestamp(),
              },
            },
          };

          // If passed, unlock next level
          if (passed) {
            updateData['reading_progress']['level_${widget.level + 1}'] = {
              'unlocked': true,
              'timestamp': FieldValue.serverTimestamp(),
            };
          }

          await FirebaseFirestore.instance
              .collection('test_results')
              .doc(user.uid)
              .set(updateData, SetOptions(merge: true));
        }
      } catch (e) {
        print('Error updating progress: $e');
      }
      Navigator.pop(context, passed ? finalScore : null);
    }
  }

  int _calculateStars(double score) {
    if (score >= 95) return 3; // Three stars for 95% or higher
    if (score >= 80) return 2; // Two stars for 85% or higher
    if (score >= 70) return 1; // One star for 70% or higher
    return 0; // No stars if below 70%
  }

  @override
  void dispose() {
    _timer?.cancel();
    _writingController.dispose();
    _audioPlayer.dispose(); // Add this line
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _questions.isEmpty) {
      return Scaffold(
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
          child: const Center(child: LoadingAnimationScreen()),
        ),
      );
    }

    // Validate index before accessing questions
    if (_currentQuestionIndex >= _questions.length) {
      setState(() {
        _currentQuestionIndex = 0;
      });
      return Scaffold(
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
          child: Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.08),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.white.withOpacity(0.1),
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
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: Colors.red.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: const Icon(
                      Icons.error_outline,
                      color: Colors.redAccent,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    "Error al cargar las preguntas",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Por favor, intenta cargar las preguntas nuevamente",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 16,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _isLoading = true;
                      });
                      _loadQuestions();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE0A307),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.refresh, size: 20),
                        SizedBox(width: 8),
                        Text(
                          "Reintentar",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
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
              // Progress and Timer Section
              Container(
                margin: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.1),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: (_currentQuestionIndex + 1) / _questions.length,
                        backgroundColor: Colors.white.withOpacity(0.1),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFFE0A307),
                        ),
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.quiz_outlined,
                                color: Colors.white70,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "${_currentQuestionIndex + 1}/${_questions.length}",
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color:
                                _timeLeft <= 10
                                    ? Colors.red.withOpacity(0.15)
                                    : Colors.green.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color:
                                  _timeLeft <= 10
                                      ? Colors.red.withOpacity(0.3)
                                      : Colors.green.withOpacity(0.3),
                              width: 1,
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
                                size: 20,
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
                      // Question Card
                      Container(
                        margin: const EdgeInsets.only(top: 20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.1),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            currentQuestion["question"],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),

                      if (currentQuestion["type"] == "comprehension") ...[
                        const SizedBox(height: 20),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.1),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              currentQuestion["text"] ?? "",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                height: 1.6,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 24),

                      // Options
                      if (currentQuestion["options"] is List)
                        ...((currentQuestion["options"] as List).map(
                          (option) => Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _selectedAnswer = option.toString();
                                });
                                Future.delayed(
                                  const Duration(milliseconds: 500),
                                  () {
                                    bool isCorrect =
                                        option ==
                                        currentQuestion["correctAnswer"];
                                    _nextQuestion(isCorrect, option.toString());
                                    _selectedAnswer = null;
                                  },
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    _selectedAnswer == option.toString()
                                        ? const Color(0xFF2ECC71)
                                        : const Color(0xFFE0A307),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                  horizontal: 24,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                elevation:
                                    _selectedAnswer == option.toString()
                                        ? 0
                                        : 4,
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      option.toString(),
                                      style: TextStyle(
                                        fontSize: 18,
                                        color: Colors.white,
                                        fontWeight:
                                            _selectedAnswer == option.toString()
                                                ? FontWeight.bold
                                                : FontWeight.w600,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                  if (_selectedAnswer == option.toString()) ...[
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
                          ),
                        )).toList(),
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
