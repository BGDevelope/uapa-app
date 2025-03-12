import 'package:flutter/material.dart';
import 'package:uapa_app/screens/progress/orto_exercise_screen.dart';

class OrtografiaResultsScreen extends StatelessWidget {
  final int level;
  final double finalScore;
  final List<Map<String, dynamic>> incorrectAnswers;

  const OrtografiaResultsScreen({
    Key? key,
    required this.level,
    required this.finalScore,
    required this.incorrectAnswers,
  }) : super(key: key);

  /// 🔹 Obtiene el número de estrellas según la puntuación
  int _getStarCount() {
    if (finalScore < 70) return 0; // No pasa
    if (finalScore >= 70 && finalScore < 80) return 1; // ⭐
    if (finalScore >= 80 && finalScore < 95) return 2; // ⭐⭐
    return 3; // ⭐⭐⭐
  }

  /// 🔹 Obtiene el color de fondo basado en el resultado
  Color _getBackgroundColor() {
    if (finalScore < 70) return Colors.redAccent[400]!;
    if (finalScore >= 70 && finalScore < 80) return Colors.orangeAccent[400]!;
    if (finalScore >= 80 && finalScore < 95) return Colors.yellow[700]!;
    return Colors.greenAccent[400]!;
  }

  @override
  Widget build(BuildContext context) {
    int starCount = _getStarCount();
    bool passed = finalScore >= 70;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF07202A), Color(0xFF0B2833)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 🏆 Encabezado
              Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      passed ? "¡Nivel Completado!" : "¡No aprobaste!",
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Nivel $level - Puntuación: ${finalScore.toStringAsFixed(2)}%",
                      style: const TextStyle(
                        fontSize: 20,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),

              // 📊 Resultado visual con color según el puntaje
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: _getBackgroundColor(),
                  child: Text(
                    "${finalScore.toStringAsFixed(0)}%",
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              // ⭐ Mostrar estrellas según el puntaje
              if (passed)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    starCount,
                    (index) =>
                        const Icon(Icons.star, color: Colors.amber, size: 40),
                  ),
                ),

              // ❌ Respuestas incorrectas
              if (incorrectAnswers.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    "Respuestas incorrectas:",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: incorrectAnswers.length,
                    itemBuilder: (context, index) {
                      final question = incorrectAnswers[index];
                      return Card(
                        color: Colors.white.withOpacity(0.1),
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        child: ListTile(
                          title: Text(
                            question["question"],
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Tu respuesta: ${question["userAnswer"]}",
                                style: const TextStyle(color: Colors.redAccent),
                              ),
                              Text(
                                "Respuesta correcta: ${question["correctAnswer"]}",
                                style: const TextStyle(
                                  color: Colors.greenAccent,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],

              const SizedBox(height: 20),

              // 🔄 Botón para repetir o continuar según el resultado
              Padding(
                padding: const EdgeInsets.all(20),
                child: ElevatedButton(
                  onPressed: () async {
                    if (!passed) {
                      // Si no pasó, repetir el nivel
                      Navigator.pop(context);
                    } else {
                      // Si aprobó, desbloquear el siguiente nivel
                      await Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/home',
                        (route) => false,
                      );

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (_) => OrtografiaExerciseScreen(
                                initialProgress: level / 100.0,
                              ),
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        passed ? Colors.orangeAccent : Colors.redAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 14,
                    ),
                  ),
                  child: Text(
                    passed ? "Continuar" : "Reintentar",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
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

Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Progreso:",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8.0,
                    ), // Espaciado extra
                    child: LinearProgressIndicator(
                      value: _exerciseCompletion.where((e) => e).length / 100.0,
                      backgroundColor: Colors.grey[300],
                      color: Colors.blueAccent,
                      minHeight: 8, // 🔹 Grosor de la barra
                    ),
                  ),
                ),
                Text(
                  "${(_exerciseCompletion.where((e) => e).length)} niveles",
                  style: const TextStyle(fontSize: 18),
                ),
              ],
            ),
          ),
