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
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Resultados del Nivel",
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF022B3A),
              const Color(0xFF063B54).withOpacity(0.95),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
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
                  children: [
                    Text(
                      passed ? "¡Felicidades! 🎉" : "¡Inténtalo de nuevo! 💪",
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      passed
                          ? "Has completado el nivel exitosamente"
                          : "Estás cerca de lograrlo",
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                passed ? Colors.green : Colors.red,
                                passed
                                    ? const Color.fromARGB(255, 13, 173, 96)
                                    : Colors.redAccent,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: (passed ? Colors.green : Colors.red)
                                    .withOpacity(0.3),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              "${score.toStringAsFixed(0)}%",
                              style: const TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              "Nivel $level",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        return Container(
                          margin: const EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(
                            Icons.star_rounded,
                            size: 45,
                            color:
                                index < stars
                                    ? const Color(0xFFE0A307)
                                    : Colors.white.withOpacity(0.2),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),

              if (passed && incorrectAnswers.isNotEmpty)
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Colors.white.withOpacity(0.7),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                "Respuestas incorrectas",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: incorrectAnswers.length,
                            itemBuilder: (context, index) {
                              final question = incorrectAnswers[index];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.1),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      question["question"],
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.close,
                                          color: Colors.red.withOpacity(0.8),
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            "Tu respuesta: ${question["selectedAnswer"] == 'null' ? 'Sin respuesta (Tiempo agotado)' : question["selectedAnswer"]}",
                                            style: TextStyle(
                                              color: Colors.red.withOpacity(
                                                0.8,
                                              ),
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.check_circle_outline,
                                          color: const Color.fromARGB(
                                            255,
                                            14,
                                            221,
                                            21,
                                          ).withOpacity(0.8),
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            "Correcta: ${question["correctAnswer"]}",
                                            style: TextStyle(
                                              color: const Color.fromARGB(
                                                255,
                                                14,
                                                221,
                                                21,
                                              ).withOpacity(0.8),
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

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
                            ? const Color(0xFFE0A307)
                            : Colors.red.withOpacity(0.8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 16,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        passed ? Icons.arrow_back : Icons.refresh,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        passed ? "Volver a los niveles" : "Reintentar",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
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
