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
    bool hasPassed = finalScore >= 70; // ✔ Define si el usuario aprobó o no

    return Scaffold(
      body: Container(
        width:
            double
                .infinity, // 🔹 Asegura que el contenedor ocupe toda la pantalla
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF022B3A), Color(0xFF022B3A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // 🏆 Encabezado de felicitaciones o mensaje de reintento
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      hasPassed
                          ? "¡Felicidades! Has completado el nivel 🎉"
                          : "¡Debes intentarlo nuevamente!",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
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

              // 📊 Resultado visual con color dinámico
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor:
                      hasPassed
                          ? Colors.greenAccent[400]
                          : Colors.redAccent[400],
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

              // 📌 Contenido principal (evita espacios en blanco)
              Expanded(
                child:
                    hasPassed && incorrectAnswers.isNotEmpty
                        ? Column(
                          children: [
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
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Tu respuesta: ${question["userAnswer"]}",
                                            style: const TextStyle(
                                              color: Colors.redAccent,
                                            ),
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
                        )
                        : const SizedBox(), // 🔹 Evita espacios innecesarios cuando se reprueba
              ),

              // 🔄 Botón para reintentar o continuar
              Padding(
                padding: const EdgeInsets.all(20),
                child: ElevatedButton(
                  onPressed: () async {
                    // Si reprobó, vuelve a intentar el nivel, si aprobó, regresa a los niveles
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
                              initialProgress:
                                  hasPassed
                                      ? level / 100.0
                                      : (level - 1) / 100.0,
                            ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        hasPassed
                            ? Colors.orangeAccent
                            : const Color.fromARGB(255, 179, 15, 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 14,
                    ),
                  ),
                  child: Text(
                    hasPassed ? "Volver a los niveles" : "Reintentar",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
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
