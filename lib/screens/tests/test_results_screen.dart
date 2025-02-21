import 'package:flutter/material.dart';
import 'package:flutter_custom_clippers/flutter_custom_clippers.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

class TestResultsScreen extends StatefulWidget {
  final int score;
  final int totalQuestions;
  final String level;
  final String userName;

  const TestResultsScreen({
    super.key,
    required this.score,
    required this.totalQuestions,
    required this.level,
    required this.userName,
  });

  @override
  _TestResultsScreenState createState() => _TestResultsScreenState();
}

class _TestResultsScreenState extends State<TestResultsScreen> {
  // Define el gradiente y el color de progreso según el nivel
  late Gradient waveGradient;
  late Color progressColor;

  @override
  void initState() {
    super.initState();
    _assignColorsByLevel();
  }

  void _assignColorsByLevel() {
    switch (widget.level.toLowerCase()) {
      case 'básico':
        // Gradiente rojizo
        waveGradient = const LinearGradient(
          colors: [Color(0xFFFF5252), Color(0xFFF44336)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        // Progreso en tonos rojos
        progressColor = Colors.redAccent;
        break;

      case 'intermedio':
        // Gradiente azul (el que tenías)
        waveGradient = const LinearGradient(
          colors: [Color(0xFF00ACC1), Color(0xFF006064)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        // Progreso en tonos azul-cian
        progressColor = Colors.cyanAccent;
        break;

      case 'avanzado':
        // Gradiente amarillo oscuro
        waveGradient = const LinearGradient(
          colors: [Color(0xFFFFD600), Color(0xFFFFAB00)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        );
        // Progreso en tonos amarillos/naranja
        progressColor = Colors.amberAccent;
        break;

      default:
        // Por defecto, uso el mismo azul si no coincide el texto del nivel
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
    double percentage = widget.score / widget.totalQuestions;

    return Scaffold(
      backgroundColor: const Color(0xFF063B54),
      body: Stack(
        children: [
          // Onda superior con gradiente que depende del nivel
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
                      "¡Evaluación de Nivel, ${widget.userName}!",
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 40),

                    // Indicador circular
                    CircularPercentIndicator(
                      radius: 100.0,
                      lineWidth: 15.0,
                      animation: true,
                      animationDuration: 1200,
                      percent: percentage,
                      center: Text(
                        "${(percentage * 100).toStringAsFixed(1)}%",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      circularStrokeCap: CircularStrokeCap.round,
                      progressColor: progressColor, // color dinámico
                      backgroundColor: Colors.white24,
                    ),
                    const SizedBox(height: 30),

                    // Tarjeta contenedora del nivel y barra de progreso lineal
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
                            "Nivel Asignado: ${widget.level}",
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Barra de nivel
                          LinearPercentIndicator(
                            lineHeight: 18.0,
                            percent: percentage,
                            barRadius: const Radius.circular(10),
                            backgroundColor: Colors.white24,
                            progressColor: progressColor, // color dinámico
                            animation: true,
                            animationDuration: 1000,
                          ),
                          const SizedBox(height: 16),

                          Text(
                            "Puntuación: ${widget.score} / ${widget.totalQuestions}",
                            style: const TextStyle(
                              fontSize: 20,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Botón para volver a Home
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/home');
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 14,
                        ),
                        backgroundColor: progressColor, // color dinámico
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
