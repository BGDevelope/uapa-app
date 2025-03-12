import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uapa_app/screens/progress/mod-reading/lectura_quiz.dart';

class LecturaExerciseScreen extends StatefulWidget {
  final double initialProgress;

  const LecturaExerciseScreen({Key? key, required this.initialProgress})
    : super(key: key);

  @override
  _LecturaExerciseScreenState createState() => _LecturaExerciseScreenState();
}

class _LecturaExerciseScreenState extends State<LecturaExerciseScreen> {
  late List<bool> _exerciseCompletion;
  late List<bool> _isUnlocked;
  late Map<int, int> _levelStars;
  late ScrollController _scrollController;
  int _nextLevel = 0;
  double lecturaProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _levelStars = {};

    _exerciseCompletion = List<bool>.filled(100, false);
    _isUnlocked = List<bool>.filled(100, false);
    _isUnlocked[0] = true; // Primer nivel siempre desbloqueado

    _loadUserProgress();
  }

  /// 🔹 Carga el progreso del usuario desde Firebase
  Future<void> _loadUserProgress() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    DocumentSnapshot<Map<String, dynamic>> userProgress =
        await FirebaseFirestore.instance
            .collection('test_results')
            .doc(user.uid)
            .get();

    if (userProgress.exists) {
      Map<String, dynamic>? data = userProgress.data();
      if (data != null) {
        if (data.containsKey("stars_lectura")) {
          Map<String, dynamic> starsMap = data["stars_lectura"];
          _levelStars = starsMap.map(
            (key, value) => MapEntry(int.parse(key), value),
          );
        }

        if (data.containsKey("completed_levels_lectura")) {
          List<dynamic> completed = data["completed_levels_lectura"];
          for (var level in completed) {
            int levelIndex = int.tryParse(level.toString()) ?? -1;
            if (levelIndex >= 1 && levelIndex <= 100) {
              _exerciseCompletion[levelIndex - 1] = true;
              if (levelIndex < 100) {
                _isUnlocked[levelIndex] = true;
              }
            }
          }
        }

        if (data.containsKey("lectura_progress")) {
          setState(() {
            lecturaProgress = (data["lectura_progress"] ?? 0.0).toDouble();
          });
        }
      }
    }
    setState(() {});
  }

  /// 🔹 Calcula las estrellas obtenidas según la puntuación
  int _calculateStars(double score) {
    if (score >= 95) return 3; // ⭐⭐⭐
    if (score >= 80) return 2; // ⭐⭐
    if (score >= 70) return 1; // ⭐
    return 0;
  }

  /// 🔹 Guarda el progreso y nivel en Firebase
  Future<void> _saveProgress(int level, int newStars) async {
    print(
      "📌 Entrando a _saveProgress con nivel: $level y estrellas: $newStars",
    );

    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    DocumentReference userRef = FirebaseFirestore.instance
        .collection('test_results')
        .doc(user.uid);

    var userProgress = await userRef.get();
    Map<String, dynamic>? data = userProgress.data() as Map<String, dynamic>?;

    int previousStars = _levelStars[level] ?? 0;
    String currentLevel = data?['level'] ?? "Básico";

    String newLevel = _determineLevel(level, currentLevel);

    if (newStars > previousStars || newLevel != currentLevel) {
      double progress = level / 100.0;

      await userRef.set({
        "stars": {level.toString(): newStars},
        "completed_levels": FieldValue.arrayUnion([level.toString()]),
        "lectura_progress": progress,
        "level": newLevel,
      }, SetOptions(merge: true));

      print("🔥 Firebase actualizado: Nuevo nivel = $newLevel");

      setState(() {
        _levelStars[level] = newStars;
        _exerciseCompletion[level - 1] = true;
        if (level < 100) {
          _isUnlocked[level] = true;
        }
      });

      _loadUserProgress();
    }
  }

  /// 🔹 Determina el nuevo nivel según el progreso
  String _determineLevel(int level, String currentLevel) {
    if (currentLevel == "Básico") {
      if (level >= 9) return "Intermedio";
      if (level >= 50) return "Avanzado";
      if (level >= 80) return "Experto";
    } else if (currentLevel == "Intermedio") {
      if (level >= 50) return "Avanzado";
      if (level >= 80) return "Experto";
    } else if (currentLevel == "Avanzado") {
      if (level >= 80) return "Experto";
      if (level >= 100) return "Máximo";
    }
    return currentLevel;
  }

  /// 🔹 Construcción de la interfaz
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        title: const Text('Ejercicios de Lectura'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 🔵 Indicador de progreso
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

          const SizedBox(height: 20),

          // 🔵 Lista de niveles
          Expanded(
            child: GridView.builder(
              controller: _scrollController,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                childAspectRatio: 1,
                crossAxisSpacing: 10,
                mainAxisSpacing: 18,
              ),
              itemCount: 100,
              itemBuilder: (context, index) {
                bool completed = _exerciseCompletion[index];
                bool unlocked = _isUnlocked[index];

                return GestureDetector(
                  onTap: () {
                    if (unlocked) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => LecturaQuizScreen(level: index + 1),
                        ),
                      );
                    }
                  },
                  child: CircleAvatar(
                    backgroundColor:
                        completed
                            ? Colors.green
                            : (unlocked ? Colors.white : Colors.grey),
                    child: Text(
                      "${index + 1}",
                      style: TextStyle(
                        color: completed ? Colors.white : Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
