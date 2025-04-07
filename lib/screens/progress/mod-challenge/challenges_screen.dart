import 'dart:async';
import 'dart:convert';
import 'package:lottie/lottie.dart';
import 'package:flutter/material.dart';
import 'package:uapa_app/firebase/services/auth_service.dart';
import 'package:uapa_app/firebase/services/openai/api_openai.dart';
import 'package:uapa_app/screens/progress/mod-challenge/results_challenge.dart';
import 'package:uapa_app/screens/progress/mod-challenge/challenge_preview_screen.dart';

class DesafiosApp extends StatefulWidget {
  const DesafiosApp({super.key});

  @override
  _DesafioAppState createState() => _DesafioAppState();
}

class _DesafioAppState extends State<DesafiosApp> {
  final AuthService _authService = AuthService();
  bool _canTakeChallenge = false;
  Duration? _timeUntilNext;
  Timer? _countdownTimer;
  String _timeDisplay = '';

  List<dynamic> data = [];
  List<String> headersData = [];
  int counter = 0;
  final int totalPreguntas = 10;
  int correctAnswers = 0;
  List<String> selectedAnswers = [];

  @override
  void initState() {
    super.initState();
    _checkChallengeAvailability();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  String decodeText(String text) {
    return utf8.decode(utf8.encode(text));
  }

  Future<void> _checkChallengeAvailability() async {
    bool canTake = await _authService.canUserTakeChallenge();
    Duration? timeLeft = await _authService.getTimeUntilNextChallenge();

    setState(() {
      _canTakeChallenge = canTake;
      _timeUntilNext = timeLeft;
    });

    if (!canTake && timeLeft != null) {
      _startCountdownTimer();
    }

    if (canTake) {
      getChallenges();
    }
  }

  void _startCountdownTimer() {
    _updateTimeDisplay();
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeUntilNext != null) {
        if (_timeUntilNext!.inSeconds <= 0) {
          timer.cancel();
          _checkChallengeAvailability();
        } else {
          setState(() {
            _timeUntilNext = Duration(seconds: _timeUntilNext!.inSeconds - 1);
            _updateTimeDisplay();
          });
        }
      }
    });
  }

  void _updateTimeDisplay() {
    if (_timeUntilNext != null) {
      int hours = _timeUntilNext!.inHours;
      int minutes = (_timeUntilNext!.inMinutes % 60);
      int seconds = (_timeUntilNext!.inSeconds % 60);
      setState(() {
        _timeDisplay = '${hours}h ${minutes}m ${seconds}s';
      });
    }
  }

  void getChallenges() async {
    String result = await assistentIA('/challenge', 'argument', []);

    if (!mounted) {
      return;
    }

    setState(() {
      try {
        result = decodeText(
          result.replaceAll('```json', '').replaceAll('```', ''),
        );

        List<dynamic> tempData = jsonDecode(result);

        if (tempData.isNotEmpty) {
          data = tempData;
          headersData = data[counter]['descripcion']?.split(':') ?? [];
        } else {
          data = [];
          headersData = [];
        }
      } catch (e) {
        print("Error parsing JSON: $e");
        data = [];
        headersData = [];
      }
    });
  }

  void answerQuestion(String answer) {
    selectedAnswers.add(answer);

    if (data.isNotEmpty &&
        counter < data.length &&
        answer == data[counter]['correctAnswer']) {
      correctAnswers++;
    }

    if (counter < totalPreguntas - 1 && counter < data.length - 1) {
      setState(() {
        counter++;
        headersData = data[counter]['descripcion']?.split(':') ?? [];
      });
    } else {
      _authService.recordChallengeCompletion(
        score: correctAnswers,
        totalQuestions: totalPreguntas,
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (context) => ResultScreen(
                correctAnswers: correctAnswers,
                totalPreguntas: totalPreguntas,
                selectedAnswers: selectedAnswers,
                data: data,
              ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    double progress = data.isNotEmpty ? (counter + 1) / totalPreguntas : 0;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          elevation: 0,
          leading: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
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
          title: Column(
            children: [
              const Text(
                'Desafío del Día',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: 0.5,
                  fontFamily: 'LobsterTwo-BoldItalic',
                ),
              ),
              Text(
                'Mejora tus conocimientos',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withOpacity(0.7),
                  letterSpacing: 0.5,
                  fontFamily: 'LobsterTwo-BoldItalic',
                ),
              ),
            ],
          ),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF0E3A5B),
                  const Color(0xFF082F49).withOpacity(0.95),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF082F49),
                const Color(0xFF0E3A5B).withOpacity(0.95),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            children: [
              if (data.isNotEmpty)
                Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.1),
                      width: 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Pregunta ${counter + 1} de $totalPreguntas',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.5,
                              fontFamily: 'LobsterTwo-BoldItalic',
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0A307).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFE0A307).withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color: Color(0xFFE0A307),
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "$correctAnswers pts",
                                  style: const TextStyle(
                                    color: Color(0xFFE0A307),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Stack(
                        children: [
                          Container(
                            width: double.infinity,
                            height: 8,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 500),
                            width: MediaQuery.of(context).size.width * progress,
                            height: 8,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFE0A307), Color(0xFFFFD700)],
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

              Expanded(
                child:
                    data.isEmpty || counter >= data.length
                        ? _buildLoadingState()
                        : _buildQuestionContent(),
              ),

              _buildExitButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    if (!_canTakeChallenge && _timeUntilNext != null) {
      return Center(
        child: SingleChildScrollView(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 30),
            padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 25),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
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
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0A307).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.timer_outlined,
                    color: const Color(0xFFE0A307).withOpacity(0.9),
                    size: 40,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  "Desafío no disponible",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                    fontFamily: 'LobsterTwo-BoldItalic',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Próximo desafío en:",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 16,
                    letterSpacing: 0.3,
                    fontFamily: 'LobsterTwo-BoldItalic',
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _timeDisplay,
                  style: const TextStyle(
                    color: Color(0xFFE0A307),
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    fontFamily: 'LobsterTwo-BoldItalic',
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Center(
      child: Container(
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset(
              'assets/animations/loaderChallenge.json',
              width: 140,
              height: 140,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ChallengePreviewScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE0A307),
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text(
                "Comenzar Desafío",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                  fontFamily: 'LobsterTwo-BoldItalic',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: Colors.white.withOpacity(0.1),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Text(
                  headersData.isNotEmpty ? headersData[0] : "Sin datos",
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 22,
                    color: Colors.white,
                    letterSpacing: 0.5,
                    fontFamily: 'LobsterTwo-BoldItalic',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Text(
                  headersData.length > 1 ? headersData[1] : "Sin descripción",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white.withOpacity(0.9),
                    height: 1.5,
                    letterSpacing: 0.3,
                    fontFamily: 'LobsterTwo-BoldItalic',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          ...data[counter]['options'].map<Widget>((option) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildOptionButton(option),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildOptionButton(String text) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE0A307).withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () => answerQuestion(text),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE0A307),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
            letterSpacing: 0.5,
            fontFamily: 'LobsterTwo-BoldItalic',
          ),
        ),
      ),
    );
  }

  Widget _buildExitButton(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(20),
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => Navigator.pop(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.redAccent.withOpacity(0.8),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: const Text(
          'Abandonar Desafío',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
            letterSpacing: 1.2,
            fontFamily: 'LobsterTwo-BoldItalic',
          ),
        ),
      ),
    );
  }
}
