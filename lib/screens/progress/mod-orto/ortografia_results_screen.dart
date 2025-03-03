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

  @override
  Widget build(BuildContext context) {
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
              // 🏆 Encabezado de felicitaciones
              Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      "¡Evaluación Completada!",
                      style: TextStyle(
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

              // 📊 Resultado visual
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor:
                      finalScore >= 80
                          ? Colors.greenAccent[400] // Verde si pasó el nivel
                          : Colors.redAccent[400], // Rojo si falló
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

              // ❌ Respuestas incorrectas para repaso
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

              // 🔄 Botón para regresar a los niveles
              Padding(
                padding: const EdgeInsets.all(20),
                child: ElevatedButton(
                  // En OrtografiaResultsScreen:
                  // En OrtografiaResultsScreen:
                  onPressed: () async {
                    // 1) Limpia toda la pila y ve a la pantalla Home
                    await Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/home',
                      (route) => false,
                    );

                    // 2) Luego, desde Home, empuja la pantalla de ejercicios
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => OrtografiaExerciseScreen(
                              initialProgress: level / 100.0,
                            ),
                      ),
                    );
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orangeAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 14,
                    ),
                  ),
                  child: const Text(
                    "Volver a los niveles",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
