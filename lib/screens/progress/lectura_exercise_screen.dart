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
        // Load reading progress for each level
        if (data.containsKey('reading_progress')) {
          Map<String, dynamic> readingProgress = Map<String, dynamic>.from(
            data['reading_progress'],
          );

          readingProgress.forEach((key, value) {
            if (key.startsWith('level_')) {
              int level = int.tryParse(key.substring(6)) ?? 0;
              if (level > 0 && level <= 100) {
                // Mark level as completed
                _exerciseCompletion[level - 1] = value['completed'] ?? false;

                // Set stars for the level
                if (value['stars'] != null) {
                  _levelStars[level] = value['stars'];
                }

                // Unlock next level if completed
                if (value['completed'] == true && level < 100) {
                  _isUnlocked[level] = true;
                }
              }
            }
          });
        }

        // Calculate total progress
        int completedLevels = _exerciseCompletion.where((e) => e).length;
        setState(() {
          lecturaProgress = completedLevels / 100.0;
        });
      }
    }
    setState(() {});
  }

  /// 🔹 Actualiza el progreso del usuario en Firebase

  /// 🔹 Construcción de la interfaz con el diseño integrado
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF022B3A),
                const Color(0xFF063B54).withOpacity(0.95),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: const Text(
          'Ejercicios de Lectura',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF022B3A),
              const Color(0xFF063B54).withOpacity(0.95),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Progress Section
              Container(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.1),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE0A307).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.trending_up,
                                color: Color(0xFFE0A307),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Tu Progreso',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${(_exerciseCompletion.where((e) => e).length / 100 * 100).toInt()}%',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFE0A307),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value:
                            _exerciseCompletion.where((e) => e).length / 100.0,
                        backgroundColor: Colors.white.withOpacity(0.1),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFFE0A307),
                        ),
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${_exerciseCompletion.where((e) => e).length} de 100 niveles completados',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),

              // Levels Grid
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    controller: _scrollController,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          childAspectRatio: 0.88,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 20,
                        ),
                    itemCount: 100,
                    itemBuilder: (context, index) {
                      bool completed = _exerciseCompletion[index];
                      bool unlocked = _isUnlocked[index];
                      int stars = _levelStars[index + 1] ?? 0;

                      return GestureDetector(
                        onTap:
                            unlocked
                                ? () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => LecturaQuizScreen(
                                            level: index + 1,
                                          ),
                                    ),
                                  );
                                }
                                : null,
                        child: Container(
                          decoration: BoxDecoration(
                            color:
                                completed
                                    ? const Color(0xFF2ECC71).withOpacity(0.15)
                                    : unlocked
                                    ? Colors.white.withOpacity(0.08)
                                    : Colors.white.withOpacity(0.03),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color:
                                  completed
                                      ? const Color(0xFF2ECC71).withOpacity(0.3)
                                      : unlocked
                                      ? Colors.white.withOpacity(0.1)
                                      : Colors.white.withOpacity(0.05),
                              width: 1,
                            ),
                            boxShadow:
                                unlocked
                                    ? [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                    : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${index + 1}',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      completed
                                          ? const Color(0xFF2ECC71)
                                          : unlocked
                                          ? Colors.white
                                          : Colors.white.withOpacity(0.3),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(
                                  3,
                                  (starIndex) => Icon(
                                    Icons.star,
                                    size: 16,
                                    color:
                                        starIndex < stars
                                            ? const Color(0xFFE0A307)
                                            : Colors.white.withOpacity(0.1),
                                  ),
                                ),
                              ),
                              if (!unlocked)
                                const Icon(
                                  Icons.lock,
                                  size: 16,
                                  color: Colors.white38,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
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
