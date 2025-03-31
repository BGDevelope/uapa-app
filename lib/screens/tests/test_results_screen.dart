import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:flutter_custom_clippers/flutter_custom_clippers.dart';

class TestResultsScreen extends StatefulWidget {
  const TestResultsScreen({Key? key}) : super(key: key);

  @override
  _TestResultsScreenState createState() => _TestResultsScreenState();
}

class _TestResultsScreenState extends State<TestResultsScreen> {
  String userName = "Cargando...";
  int score = 0;
  int totalQuestions = 1;
  String level = "Cargando...";
  bool isLoading = true;

  late Gradient waveGradient;
  late Color progressColor;

  @override
  void initState() {
    super.initState();
    // Inicializamos el diseño por defecto mientras se obtienen los datos
    _assignColorsByLevel();
    _fetchTestResults();
  }

  /// Obtiene los resultados del test desde Firebase
  Future<void> _fetchTestResults() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      String uid = user.uid;
      DocumentSnapshot<Map<String, dynamic>> testResult =
          await FirebaseFirestore.instance
              .collection('test_results')
              .doc(uid)
              .get();

      if (testResult.exists) {
        setState(() {
          userName = testResult.data()?['name'] ?? "Usuario";
          score = testResult.data()?['score'] ?? 0;
          totalQuestions = testResult.data()?['totalQuestions'] ?? 1;
          level = testResult.data()?['level'] ?? "Desconocido";
          isLoading = false;
          _assignColorsByLevel();
        });
      } else {
        // Si no existen resultados en 'test_results', se consulta en 'users'
        DocumentSnapshot<Map<String, dynamic>> userDoc =
            await FirebaseFirestore.instance.collection('users').doc(uid).get();
        setState(() {
          userName = userDoc.data()?['name'] ?? "Usuario";
          isLoading = false;
          _assignColorsByLevel();
        });
      }
    }
  }

  /// Asigna el gradiente y color de progreso según el nivel obtenido
  void _assignColorsByLevel() {
    switch (level.toLowerCase()) {
      case 'básico':
        waveGradient = const LinearGradient(
          colors: [Color(0xFFFF5252), Color(0xFFF44336)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        progressColor = Colors.redAccent;
        break;
      case 'intermedio':
        waveGradient = const LinearGradient(
          colors: [Color(0xFF00ACC1), Color(0xFF006064)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        progressColor = Colors.cyanAccent;
        break;
      case 'avanzado':
        waveGradient = const LinearGradient(
          colors: [Color(0xFFFFD600), Color(0xFFFFAB00)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        progressColor = Colors.amberAccent;
        break;
      default:
        waveGradient = const LinearGradient(
          colors: [Color(0xFF00ACC1), Color(0xFF006064)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        progressColor = Colors.greenAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    double percentage = totalQuestions > 0 ? (score / totalQuestions) : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFF063B54),
      body:
          isLoading
              ? const Center(
                child: CircularProgressIndicator(color: Colors.white),
              )
              : Stack(
                children: [
                  // Top wave with dynamic gradient
                  ClipPath(
                    clipper: WaveClipperTwo(flip: true, reverse: false),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.3,
                      decoration: BoxDecoration(gradient: waveGradient),
                    ),
                  ),
                  // Bottom wave for additional design
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: ClipPath(
                      clipper: WaveClipperOne(reverse: true),
                      child: Container(
                        height: 100,
                        decoration: BoxDecoration(
                          gradient: waveGradient.scale(0.8),
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          // Header with user info
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.2),
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  "¡Felicitaciones!",
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: progressColor,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black.withOpacity(0.3),
                                        offset: const Offset(2, 2),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  userName,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 40),
                          // Circular progress indicator with animation
                          Hero(
                            tag: 'resultProgress',
                            child: CircularPercentIndicator(
                              radius: 120.0,
                              lineWidth: 18.0,
                              animation: true,
                              animationDuration: 2000,
                              percent: percentage,
                              center: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    "${(percentage * 100).toStringAsFixed(0)}%",
                                    style: TextStyle(
                                      fontSize: 36,
                                      fontWeight: FontWeight.bold,
                                      color: progressColor,
                                    ),
                                  ),
                                  Text(
                                    "Completado",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.white.withOpacity(0.8),
                                    ),
                                  ),
                                ],
                              ),
                              circularStrokeCap: CircularStrokeCap.round,
                              progressColor: progressColor,
                              backgroundColor: Colors.white12,
                            ),
                          ),
                          const SizedBox(height: 40),
                          // Level card with glass effect
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: progressColor.withOpacity(0.3),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: progressColor.withOpacity(0.1),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.star_rounded,
                                      color: progressColor,
                                      size: 32,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "Nivel $level",
                                      style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: progressColor,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                LinearPercentIndicator(
                                  lineHeight: 20.0,
                                  percent: percentage,
                                  barRadius: const Radius.circular(12),
                                  backgroundColor: Colors.white12,
                                  progressColor: progressColor,
                                  animation: true,
                                  animationDuration: 1500,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 0,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  "$score de $totalQuestions respuestas correctas",
                                  style: const TextStyle(
                                    fontSize: 18,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 40),
                          // Action button
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pushReplacementNamed(context, '/home');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: progressColor,
                              foregroundColor: Colors.black87,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 16,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 8,
                              shadowColor: progressColor.withOpacity(0.5),
                            ),
                            icon: const Icon(Icons.home_rounded),
                            label: const Text(
                              "Ir al Inicio",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
    );
  }
}
