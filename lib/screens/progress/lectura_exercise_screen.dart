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
  int _nextLevel = 0; // Para seguir la lógica de desbloqueo visual
  double lecturaProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _levelStars = {};
    _exerciseCompletion = List<bool>.filled(100, false);
    _isUnlocked = List<bool>.filled(100, false);
    _isUnlocked[0] = true; // El primer nivel siempre desbloqueado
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
            (key, value) => MapEntry(int.parse(key), (value as num).toInt()),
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

  /// 🔹 Construcción de la interfaz con el diseño integrado
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF022B3A), Color(0xFF063B54)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 28, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Ejercicios de Lectura',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF063B54), Color.fromARGB(255, 3, 62, 73)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 🔹 Indicador de progreso
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(
                        Icons.trending_up,
                        color: Colors.amberAccent,
                        size: 28,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Progreso:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${_exerciseCompletion.where((e) => e).length} niveles',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.white70,
                    ),
                  ),
                  SizedBox(
                    width: 120,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value:
                            _exerciseCompletion.where((e) => e).length / 100.0,
                        backgroundColor: Colors.white24,
                        valueColor: AlwaysStoppedAnimation(
                          Colors.amberAccent.withOpacity(0.9),
                        ),
                        minHeight: 8,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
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
                  int stars = _levelStars[index + 1] ?? 0;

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
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                completed
                                    ? const Color.fromARGB(66, 41, 251, 149)
                                    : unlocked
                                    ? Colors.white.withOpacity(0.9)
                                    : Colors.grey.withOpacity(0.5),
                            border: Border.all(
                              color:
                                  completed
                                      ? Colors.transparent
                                      : unlocked
                                      ? Colors.black26
                                      : Colors.grey,
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color:
                                    completed
                                        ? Colors.white
                                        : unlocked
                                        ? Colors.black87
                                        : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        // 🔹 Posicionar las estrellas en la parte inferior
                        Positioned(
                          bottom: 7,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              3,
                              (starIndex) => Icon(
                                Icons.star,
                                size: 14,
                                color:
                                    starIndex < stars
                                        ? const Color.fromARGB(255, 228, 173, 5)
                                        : Colors.grey.withOpacity(0.5),
                              ),
                            ),
                          ),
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
    );
  }
}
