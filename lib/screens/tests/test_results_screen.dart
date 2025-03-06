import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
              ? const Center(child: CircularProgressIndicator())
              : Stack(
                children: [
                  // Onda superior con gradiente dinámico según el nivel
                  ClipPath(
                    clipper: WaveClipperTwo(flip: true, reverse: false),
                    child: Container(
                      height: 200,
                      decoration: BoxDecoration(gradient: waveGradient),
                    ),
                  ),
                  SafeArea(
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "¡Evaluación de Nivel, $userName!",
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 40),
                            // Indicador circular del porcentaje
                            CircularPercentIndicator(
                              radius: 100.0,
                              lineWidth: 15.0,
                              animation: true,
                              animationDuration: 1200,
                              percent: percentage,
                              center: Text(
                                "${(percentage * 100).toStringAsFixed(0)}%",
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              circularStrokeCap: CircularStrokeCap.round,
                              progressColor: progressColor,
                              backgroundColor: Colors.white24,
                            ),
                            const SizedBox(height: 30),
                            // Tarjeta que muestra el nivel y la puntuación
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.3),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 8,
                                    offset: const Offset(2, 2),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    "Nivel Asignado: $level",
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  LinearPercentIndicator(
                                    lineHeight: 18.0,
                                    percent: percentage,
                                    barRadius: const Radius.circular(10),
                                    backgroundColor: Colors.white24,
                                    progressColor: progressColor,
                                    animation: true,
                                    animationDuration: 1000,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    "Puntuación: $score / $totalQuestions",
                                    style: const TextStyle(
                                      fontSize: 20,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 40),
                            // Botón para volver a la página principal
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pushReplacementNamed(
                                  context,
                                  '/home',
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 14,
                                ),
                                backgroundColor: progressColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 5,
                              ),
                              child: const Text(
                                "Ir a la Página Principal",
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.black87,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 40),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
    );
  }
}
