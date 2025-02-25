import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:uapa_app/screens/login_screen.dart';
import 'package:uapa_app/screens/archive/database.dart';
import 'package:uapa_app/screens/tests/question_bank.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uapa_app/screens/tests/test_results_screen.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class LevelTestScreen extends StatefulWidget {
  const LevelTestScreen({Key? key}) : super(key: key);

  @override
  _LevelTestScreenState createState() => _LevelTestScreenState();
}

class _LevelTestScreenState extends State<LevelTestScreen>
    with SingleTickerProviderStateMixin {
  int _score = 0;
  int _currentQuestion = 0;
  bool _isAnswered = false;
  late List<Map<String, dynamic>> _questions;

  final AudioPlayer _audioPlayer = AudioPlayer();

  // Animación del fondo
  late AnimationController _bgController;
  late Animation<Alignment> _bgAnimation;

  // Timer (por ejemplo, 10 segundos por pregunta)
  Timer? _timer;
  int _timeLeft = 10;
  final int _maxTime = 10;
  bool _hasWarned = false; // Bandera para reproducir el sonido solo una vez

  @override
  void initState() {
    super.initState();
    // Inicializar las preguntas aleatorias
    _questions = getRandomQuestions();

    // Marcar el test como "en progreso"
    _setTestInProgress();

    // Inicializar la animación del fondo
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    _bgAnimation = Tween<Alignment>(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).animate(CurvedAnimation(parent: _bgController, curve: Curves.easeInOut));
    _bgController.repeat(reverse: true);

    // Iniciar el timer para la primera pregunta
    _startTimer();
  }

  @override
  void dispose() {
    _bgController.dispose();
    _audioPlayer.dispose();
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _setTestInProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('test_in_progress', true);
  }

  void _playSound(bool isCorrect) async {
    String assetPath =
        isCorrect ? "sounds/correct.mp3" : "sounds/incorrect.mp3";
    await _audioPlayer.play(AssetSource(assetPath));
  }

  // Función para reproducir el sonido de advertencia
  void _playWarningSound() async {
    await _audioPlayer.play(AssetSource("sounds/warning.wav"));
  }

  void _startTimer() {
    setState(() {
      _timeLeft = _maxTime;
      _hasWarned = false; // Reiniciamos la bandera para la nueva pregunta
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
        // Si quedan 5 segundos y aún no se ha reproducido el sonido de advertencia
        if (_timeLeft == 5 && !_hasWarned) {
          _hasWarned = true;
          _playWarningSound();
        }
      } else {
        _timer?.cancel();
        _answerQuestion(-1); // Marcar respuesta incorrecta por no contestar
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
        _startTimer(); // Reinicia el timer para la siguiente pregunta
      } else {
        _showFinalScore();
      }
    });
  }

  void _showFinalScore() async {
    String level;
    if (_score <= 2) {
      level = 'Básico';
    } else if (_score <= 4) {
      level = 'Intermedio';
    } else {
      level = 'Avanzado';
    }

    final prefs = await SharedPreferences.getInstance();
    Map<String, dynamic>? user = await getLoggedInUser();

    if (user != null) {
      int index = fakeDatabase.indexWhere(
        (element) => element['email'] == user['email'],
      );
      if (index != -1) {
        fakeDatabase[index]['score'] = _score;
        fakeDatabase[index]['totalQuestions'] = _questions.length;
        fakeDatabase[index]['level'] = level;
        fakeDatabase[index]['timestamp'] =
            DateTime.now().millisecondsSinceEpoch;
        await saveDatabase();
      }

      String key = testCompletedKey(user['email']);
      bool hasCompletedTestBefore = prefs.getBool(key) ?? false;

      // 🔹 Guardamos el nivel en SharedPreferences
      await prefs.setString('${user['email']}_level', level);
      await prefs.setBool(key, true);

      if (mounted) {
        if (hasCompletedTestBefore) {
          // 🔹 Si el usuario ya completó el test en una sesión anterior, lo enviamos a la pantalla principal
          Navigator.pushReplacementNamed(context, '/home');
        } else {
          // 🔹 Si es la primera vez completando el test en esta sesión, mostramos la pantalla de resultados
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder:
                  (context) => TestResultsScreen(
                    score: _score,
                    totalQuestions: _questions.length,
                    level: level,
                    userName: user['name'] ?? 'Usuario',
                  ),
            ),
          );
        }
      }
    }
  }

  /// Widget para mostrar el timer en un reloj circular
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
                      // Reloj circular para el tiempo restante
                      buildTimer(),
                      const SizedBox(height: 20),
                      // Texto de "Pregunta X de Y"
                      Text(
                        "Pregunta ${_currentQuestion + 1} de ${_questions.length}",
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Barra de progreso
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
                      // Contenedor para la pregunta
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
                      // Botones para las opciones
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

// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:audioplayers/audioplayers.dart';
// import 'package:uapa_app/screens/archive/database.dart';
// import 'package:uapa_app/screens/tests/question_bank.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:uapa_app/screens/services/test_service.dart';
// import 'package:uapa_app/screens/tests/test_results_screen.dart';
// import 'package:percent_indicator/circular_percent_indicator.dart';

// class LevelTestScreen extends StatefulWidget {
//   const LevelTestScreen({Key? key}) : super(key: key);

//   @override
//   _LevelTestScreenState createState() => _LevelTestScreenState();
// }

// class _LevelTestScreenState extends State<LevelTestScreen>
//     with SingleTickerProviderStateMixin {
//   int _score = 0;
//   int _currentQuestion = 0;
//   bool _isAnswered = false;
//   late List<Map<String, dynamic>> _questions;

//   final AudioPlayer _audioPlayer = AudioPlayer();

//   // Animación del fondo
//   late AnimationController _bgController;
//   late Animation<Alignment> _bgAnimation;

//   // Timer (por ejemplo, 10 segundos por pregunta)
//   Timer? _timer;
//   int _timeLeft = 10;
//   final int _maxTime = 10;
//   bool _hasWarned = false; // Bandera para reproducir el sonido solo una vez

//   @override
//   void initState() {
//     super.initState();
//     // Inicializar las preguntas aleatorias
//     _questions = getRandomQuestions();

//     // Marcar el test como "en progreso"
//     _setTestInProgress();

//     // Inicializar la animación del fondo
//     _bgController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 5),
//     );
//     _bgAnimation = Tween<Alignment>(
//       begin: Alignment.topLeft,
//       end: Alignment.bottomRight,
//     ).animate(CurvedAnimation(parent: _bgController, curve: Curves.easeInOut));
//     _bgController.repeat(reverse: true);

//     // Iniciar el timer para la primera pregunta
//     _startTimer();
//   }

//   @override
//   void dispose() {
//     _bgController.dispose();
//     _audioPlayer.dispose();
//     _timer?.cancel();
//     super.dispose();
//   }

//   Future<void> _setTestInProgress() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool('test_in_progress', true);
//   }

//   void _playSound(bool isCorrect) async {
//     String assetPath =
//         isCorrect ? "sounds/correct.mp3" : "sounds/incorrect.mp3";
//     await _audioPlayer.play(AssetSource(assetPath));
//   }

//   // Función para reproducir el sonido de advertencia
//   void _playWarningSound() async {
//     await _audioPlayer.play(AssetSource("sounds/warning.wav"));
//   }

//   void _startTimer() {
//     setState(() {
//       _timeLeft = _maxTime;
//       _hasWarned = false; // Reiniciamos la bandera para la nueva pregunta
//     });
//     _timer?.cancel();
//     _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (_timeLeft > 0) {
//         setState(() {
//           _timeLeft--;
//         });
//         // Si quedan 5 segundos y aún no se ha reproducido el sonido de advertencia
//         if (_timeLeft == 5 && !_hasWarned) {
//           _hasWarned = true;
//           _playWarningSound();
//         }
//       } else {
//         _timer?.cancel();
//         _answerQuestion(-1); // Marcar respuesta incorrecta por no contestar
//       }
//     });
//   }

//   void _answerQuestion(int selectedIndex) {
//     if (_isAnswered) return;
//     bool isCorrect =
//         selectedIndex == _questions[_currentQuestion]['correctIndex'];
//     _playSound(isCorrect);

//     setState(() {
//       _isAnswered = true;
//       if (isCorrect) _score++;
//     });

//     _timer?.cancel();

//     Future.delayed(const Duration(seconds: 1), () {
//       if (_currentQuestion < _questions.length - 1) {
//         setState(() {
//           _currentQuestion++;
//           _isAnswered = false;
//         });
//         _startTimer(); // Reinicia el timer para la siguiente pregunta
//       } else {
//         _showFinalScore();
//       }
//     });
//   }

//   // Dentro de _LevelTestScreenState
//   void _showFinalScore() async {
//     // Determina el nivel basado en el score
//     String level;
//     if (_score <= 2) {
//       level = 'Básico';
//     } else if (_score <= 4) {
//       level = 'Intermedio';
//     } else {
//       level = 'Avanzado';
//     }

//     // Obtén el usuario (por ejemplo, desde SharedPreferences, donde guardaste la sesión al login)
//     final Map<String, dynamic>? user = await getLoggedInUser();
//     if (user == null) {
//       Navigator.pushReplacementNamed(context, '/login');
//       return;
//     }

//     // Asegúrate de que el objeto usuario incluya el 'id'
//     final int userId =
//         user['id']; // Esto depende de cómo almacenes el objeto al hacer login

//     // Llama al servicio para enviar el resultado del test
//     final testService = TestService();
//     final result = await testService.submitTestResult(
//       userId: userId,
//       score: _score,
//       totalQuestions: _questions.length,
//       level: level,
//     );

//     if (result != null) {
//       // Navega a la pantalla de resultados o actualiza la UI según lo necesites
//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(
//           builder:
//               (context) => TestResultsScreen(
//                 score: _score,
//                 totalQuestions: _questions.length,
//                 level: level,
//                 userName: user['name'] ?? 'Usuario',
//               ),
//         ),
//       );
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text("Error al registrar el resultado del test."),
//         ),
//       );
//     }
//   }

//   /// Widget para mostrar el timer en un reloj circular
//   Widget buildTimer() {
//     double percent = _timeLeft / _maxTime;
//     return CircularPercentIndicator(
//       radius: 60.0,
//       lineWidth: 8.0,
//       percent: percent,
//       center: Text(
//         "$_timeLeft s",
//         style: const TextStyle(
//           fontSize: 18,
//           fontWeight: FontWeight.bold,
//           color: Colors.white,
//         ),
//       ),
//       progressColor: Colors.redAccent,
//       backgroundColor: Colors.white24,
//       circularStrokeCap: CircularStrokeCap.round,
//       animation: true,
//       animateFromLastPercent: true,
//       animationDuration: 500,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: AnimatedBuilder(
//         animation: _bgAnimation,
//         builder: (context, child) {
//           return Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: _bgAnimation.value,
//                 end: Alignment.bottomLeft,
//                 colors: const [Color(0xFF061A40), Color(0xFF000814)],
//               ),
//             ),
//             child: SafeArea(
//               child: Center(
//                 child: SingleChildScrollView(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 24,
//                     vertical: 16,
//                   ),
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       // Reloj circular para el tiempo restante
//                       buildTimer(),
//                       const SizedBox(height: 20),
//                       // Texto de "Pregunta X de Y"
//                       Text(
//                         "Pregunta ${_currentQuestion + 1} de ${_questions.length}",
//                         style: const TextStyle(
//                           color: Colors.white70,
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       const SizedBox(height: 10),
//                       // Barra de progreso
//                       SizedBox(
//                         width: 200,
//                         child: LinearProgressIndicator(
//                           value: (_currentQuestion + 1) / _questions.length,
//                           backgroundColor: Colors.white24,
//                           valueColor: const AlwaysStoppedAnimation<Color>(
//                             Color(0xFFFFC300),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 30),
//                       // Contenedor para la pregunta
//                       Container(
//                         padding: const EdgeInsets.all(16),
//                         decoration: BoxDecoration(
//                           color: const Color.fromARGB(255, 235, 182, 8),
//                           borderRadius: BorderRadius.circular(12),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black.withOpacity(0.3),
//                               blurRadius: 8,
//                               offset: const Offset(2, 4),
//                             ),
//                           ],
//                         ),
//                         child: Text(
//                           _questions[_currentQuestion]['question'],
//                           style: const TextStyle(
//                             fontSize: 22,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.black,
//                           ),
//                           textAlign: TextAlign.center,
//                         ),
//                       ),
//                       const SizedBox(height: 20),
//                       // Botones para las opciones
//                       ...List.generate(
//                         _questions[_currentQuestion]['options'].length,
//                         (index) {
//                           bool isCorrectIndex =
//                               index ==
//                               _questions[_currentQuestion]['correctIndex'];
//                           return AnimatedContainer(
//                             duration: const Duration(milliseconds: 300),
//                             margin: const EdgeInsets.only(bottom: 10),
//                             width: double.infinity,
//                             child: ElevatedButton(
//                               onPressed: () => _answerQuestion(index),
//                               style: ElevatedButton.styleFrom(
//                                 padding: const EdgeInsets.symmetric(
//                                   vertical: 14,
//                                 ),
//                                 backgroundColor:
//                                     _isAnswered
//                                         ? (isCorrectIndex
//                                             ? Colors.green
//                                             : Colors.red)
//                                         : const Color(0xFF1B263B),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 elevation: 6,
//                               ),
//                               child: Text(
//                                 _questions[_currentQuestion]['options'][index],
//                                 style: const TextStyle(
//                                   fontSize: 18,
//                                   color: Colors.white,
//                                 ),
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
