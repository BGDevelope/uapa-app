import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ResultadoLecturaScreen extends StatelessWidget {
  final int level;
  final double score;
  final List<Map<String, dynamic>> incorrectAnswers;

  const ResultadoLecturaScreen({
    Key? key,
    required this.level,
    required this.score,
    required this.incorrectAnswers,
  }) : super(key: key);

  /// 🔹 Determina cuántas estrellas recibe el usuario
  int _calculateStars() {
    if (score >= 95) return 3; // ⭐⭐⭐
    if (score >= 80) return 2; // ⭐⭐
    if (score >= 70) return 1; // ⭐
    return 0; // No aprobado
  }

  /// 🔹 Guarda el progreso en Firebase
  Future<void> _saveProgress() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    int stars = _calculateStars();

    DocumentReference userRef = FirebaseFirestore.instance
        .collection('test_results')
        .doc(user.uid);

    await userRef.set({
      "stars_lectura": {level.toString(): stars},
      "completed_levels_lectura":
          stars > 0
              ? FieldValue.arrayUnion([level.toString()])
              : FieldValue.arrayRemove([
                level.toString(),
              ]), // No marca completado si no pasa
      "lectura_progress": level / 100.0,
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    int stars = _calculateStars();
    bool passed = stars > 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Resultados del Nivel",
          style: TextStyle(color: Colors.white, fontSize: 24),
        ),
        centerTitle: true,
        backgroundColor: Color(0xFF022B3A),
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF022B3A), Color(0xFF022B3A)],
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
                      passed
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
                      "Nivel $level - Puntuación: ${score.toStringAsFixed(2)}%",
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
                          passed
                              ? Colors.greenAccent[400]
                              : Colors.redAccent[400],
                      child: Text(
                        "${score.toStringAsFixed(0)}%",
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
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
                    ),
                  ],
                ),
              ),

              // 📌 Contenido principal (evita espacios en blanco)
              Expanded(
                child:
                    passed && incorrectAnswers.isNotEmpty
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
                                            "Tu respuesta: ${question["selectedAnswer"]}",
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
                    await _saveProgress();
                    if (passed) {
                      Navigator.pop(context);
                    } else {
                      Navigator.pop(context, "retry");
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        passed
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
                    passed ? "Volver a los niveles" : "Reintentar",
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
