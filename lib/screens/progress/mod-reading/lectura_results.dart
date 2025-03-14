import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ResultadoLecturaScreen extends StatelessWidget {
  final int level;
  final double score;

  const ResultadoLecturaScreen({
    Key? key,
    required this.level,
    required this.score,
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
        title: const Text("Resultados del Nivel"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ✅ Mensaje de resultado
              Text(
                passed
                    ? "¡Felicidades! Has completado el nivel $level"
                    : "No alcanzaste la puntuación mínima. Debes repetir el nivel.",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // ⭐⭐ Mostrar estrellas obtenidas
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  return Icon(
                    index < stars ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 40,
                  );
                }),
              ),
              const SizedBox(height: 20),

              // 🎯 Mostrar la puntuación obtenida
              Text(
                "Puntuación: ${score.toInt()}",
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),

              // 🔘 Botón para avanzar si pasó o repetir si falló
              ElevatedButton(
                onPressed: () async {
                  await _saveProgress();
                  if (passed) {
                    Navigator.pop(context);
                  } else {
                    Navigator.pop(context, "retry");
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: passed ? Colors.green : Colors.red,
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 30,
                  ),
                ),
                child: Text(
                  passed ? "Continuar al siguiente nivel" : "Reintentar nivel",
                  style: const TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
