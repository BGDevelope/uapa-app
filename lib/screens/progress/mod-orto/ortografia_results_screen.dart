import 'package:flutter/material.dart';
import 'package:uapa_app/screens/progress/orto_exercise_screen.dart';

class OrtografiaResultsScreen extends StatelessWidget {
  final int level;
  final double finalScore;
  final List<Map<String, dynamic>> incorrectAnswers;

  const OrtografiaResultsScreen({
    super.key,
    required this.level,
    required this.finalScore,
    required this.incorrectAnswers,
  });

  /// 🔹 Método para obtener las estrellas según la puntuación
  Widget _getStars() {
    int stars;
    if (finalScore >= 95) {
      stars = 3; // ⭐⭐⭐
    } else if (finalScore >= 80) {
      stars = 2; // ⭐⭐
    } else if (finalScore >= 70) {
      stars = 1; // ⭐
    } else {
      stars = 0; // ❌ No pasa
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        3, // Siempre se muestran tres estrellas
        (index) => Icon(
          Icons.star,
          color:
              index < stars
                  ? Colors.amber
                  : const Color.fromARGB(
                    78,
                    194,
                    187,
                    187,
                  ), // Las estrellas vacías son grises
          size: 40,
        ),
      ),
    );
  }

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

              // 📊 Resultado visual con color dinámico y estrellas
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    CircleAvatar(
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
                    const SizedBox(height: 10),
                    _getStars(), // 🔹 Muestra las estrellas dinámicamente
                  ],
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
                                    color: const Color.fromARGB(
                                      255,
                                      137,
                                      181,
                                      182,
                                    ).withOpacity(0.1),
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
                  onPressed: () {
                    // 🔹 Obtener el contexto antes de que se desmonte el widget
                    final currentContext = context;

                    // 🔹 Cerrar la pantalla actual y navegar a 'home'
                    Navigator.popAndPushNamed(
                      currentContext,
                      '/home',
                      arguments: {
                        'initialProgress':
                            hasPassed ? level / 100.0 : (level - 1) / 100.0,
                      },
                    );

                    // 🔹 Esperar a que la navegación inicial se complete antes de hacer otra navegación
                    Future.delayed(const Duration(milliseconds: 300), () {
                      if (currentContext.mounted) {
                        Navigator.push(
                          currentContext,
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
                      }
                    });
                  },

                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        hasPassed
                            ? const Color.fromARGB(255, 219, 128, 8)
                            : const Color.fromARGB(255, 246, 62, 62),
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
