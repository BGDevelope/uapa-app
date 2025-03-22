import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:uapa_app/screens/progress/orto_exercise_screen.dart';
import 'package:uapa_app/screens/progress/lectura_exercise_screen.dart';
import 'package:uapa_app/screens/progress/mod-orto/dictionary_screen.dart';
import 'package:uapa_app/screens/progress/mod-challenge/challenges_screen.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({Key? key}) : super(key: key);

  @override
  _ProgressScreenState createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  double lecturaProgress = 0.0;
  double ortografiaProgress = 0.0;
  String lecturaLevel = "No evaluado";
  String ortografiaLevel = "No evaluado";
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserProgress();
  }

  /// Obtiene el progreso del usuario desde Firebase
  Future<void> _loadUserProgress() async {
    setState(() => isLoading = true);
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      String uid = user.uid;
      DocumentSnapshot<Map<String, dynamic>> userProgress =
          await FirebaseFirestore.instance
              .collection('test_results')
              .doc(uid)
              .get();

      if (userProgress.exists) {
        Map<String, dynamic>? data = userProgress.data();
        // Calculate reading progress based on completed levels
        if (data != null && data.containsKey('reading_progress')) {
          Map<String, dynamic> readingProgress = Map<String, dynamic>.from(
            data['reading_progress'],
          );
          int completedLevels =
              readingProgress.values
                  .where((level) => level['completed'] == true)
                  .length;
          setState(() {
            lecturaProgress = completedLevels / 100.0; // Total levels is 100
            ortografiaLevel = data['level'] ?? "No evaluado";
            lecturaLevel = _mapTestLevel(ortografiaLevel);
            ortografiaProgress =
                (data['ortografia_progress'] ?? 0.0).toDouble();
          });
        } else {
          setState(() {
            lecturaProgress = 0.0;
            ortografiaLevel = data?['level'] ?? "No evaluado";
            lecturaLevel = _mapTestLevel(ortografiaLevel);
            ortografiaProgress =
                (data?['ortografia_progress'] ?? 0.0).toDouble();
          });
        }
      }
    }
    setState(() => isLoading = false);
  }

  /// Mapea el nivel obtenido para definir el nivel de lectura
  String _mapTestLevel(String? level) {
    if (level == null || level.trim().isEmpty) {
      return 'No evaluado';
    }
    String cleanedLevel = level.toLowerCase().trim();
    if (cleanedLevel == 'básico' || cleanedLevel == 'intermedio')
      return 'Básico';
    if (cleanedLevel == 'avanzado') return 'Intermedio';
    return 'No evaluado';
  }

  /// Actualiza en Firebase el progreso del módulo indicado
  Future<void> _updateProgress(String module, double progress) async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      String uid = user.uid;
      await FirebaseFirestore.instance
          .collection('test_results')
          .doc(uid)
          .update({module: progress});

      setState(() {
        if (module == 'ortografia_progress') {
          ortografiaProgress = progress;
        } else if (module == 'lectura_progress') {
          lecturaProgress = progress;
        }
      });

      print("✅ Se ha actualizado $module en Firebase con valor: $progress");
    }
  }

  /// Retorna un mensaje motivacional según el progreso total
  String _getMotivationalMessage(double progress) {
    if (progress == 0) {
      return "¡Ahora es el momento de empezar!";
    } else if (progress > 0 && progress <= 0.1) {
      return "¡Sigues avanzando, sigue así!";
    } else if (progress > 0.1 && progress <= 0.3) {
      return "¡Tu esfuerzo está dando frutos!";
    } else if (progress > 0.3 && progress <= 0.5) {
      return "¡Ya estás a más de la mitad, no te detengas!";
    } else if (progress > 0.5 && progress <= 0.7) {
      return "¡Increíble progreso, estás cerca de la meta!";
    } else if (progress > 0.7 && progress <= 0.9) {
      return "¡Eres imparable, casi lo logras!";
    } else {
      return "¡Felicidades, lograste tu objetivo! 🎉";
    }
  }

  @override
  Widget build(BuildContext context) {
    double totalProgress = (lecturaProgress + ortografiaProgress) / 2;
    String motivationalMessage = _getMotivationalMessage(totalProgress);

    return Scaffold(
      backgroundColor: const Color.fromARGB(64, 4, 64, 92),
      body: SafeArea(
        child:
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                  children: [
                    // Mensaje motivacional y barra de progreso general
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 20.0,
                      ),
                      child: Column(
                        children: [
                          Text(
                            motivationalMessage,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 15),
                          // Container(
                          //   decoration: BoxDecoration(
                          //     borderRadius: BorderRadius.circular(15),
                          //     gradient: LinearGradient(
                          //       colors: [
                          //         Colors.white.withOpacity(0.1),
                          //         Colors.white.withOpacity(0.05),
                          //       ],
                          //       begin: Alignment.topLeft,
                          //       end: Alignment.bottomRight,
                          //     ),
                          //     boxShadow: [
                          //       BoxShadow(
                          //         color: Colors.black54.withOpacity(0.2),
                          //         blurRadius: 10,
                          //         offset: const Offset(0, 4),
                          //       ),
                          //     ],
                          //     border: Border.all(
                          //       color: Colors.white.withOpacity(0.2),
                          //     ),
                          //   ),
                          //   padding: const EdgeInsets.symmetric(
                          //     horizontal: 15,
                          //     vertical: 12,
                          //   ),
                          //   child: Column(
                          //     children: [
                          //       ClipRRect(
                          //         borderRadius: BorderRadius.circular(10),
                          //         child: LinearProgressIndicator(
                          //           value: totalProgress,
                          //           backgroundColor: Colors.white24,
                          //           valueColor:
                          //               const AlwaysStoppedAnimation<Color>(
                          //                 Color(0xFFE0A307),
                          //               ),
                          //           minHeight: 14,
                          //         ),
                          //       ),
                          //       const SizedBox(height: 10),
                          //       Text(
                          //         "${(totalProgress * 100).toStringAsFixed(0)}% completado",
                          //         style: const TextStyle(
                          //           fontSize: 18,
                          //           fontWeight: FontWeight.bold,
                          //           color: Colors.white,
                          //           shadows: [
                          //             Shadow(
                          //               color: Colors.black45,
                          //               blurRadius: 5,
                          //               offset: Offset(0, 2),
                          //             ),
                          //           ],
                          //         ),
                          //       ),
                          //     ],
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                    // Lista de módulos
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            _buildModuleCard(
                              title: "Mod. Lectura",
                              progress: lecturaProgress,
                              level: lecturaLevel,
                              progressKey: 'lectura_progress',
                            ),
                            const SizedBox(height: 20),
                            _buildModuleCard(
                              title: "Mod. Ortografía",
                              progress: ortografiaProgress,
                              level: ortografiaLevel,
                              progressKey: 'ortografia_progress',
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),
                    _buildFeatureCard(
                      title: "Diccionario",
                      description: "Consulta términos y mejora tu vocabulario.",
                      icon: Icons.menu_book_rounded,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DiccionarioScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    _buildFeatureCard(
                      title: "Modo Desafío",
                      description:
                          "Enfrenta retos y pon a prueba tus habilidades.",
                      icon: Icons.bolt_rounded,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => DesafiosApp(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF0E3A5B),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 40, color: const Color(0xFFE0A307)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white54),
          ],
        ),
      ),
    );
  }

  Widget _buildModuleCard({
    required String title,
    required double progress,
    required String level,
    required String progressKey,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF0E3A5B),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black38,
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircularPercentIndicator(
              radius: 50.0,
              lineWidth: 10.0,
              percent: progress,
              center: Text(
                "${(progress * 100).toStringAsFixed(0)}%",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              progressColor: const Color(0xFFE0A307),
              backgroundColor: Colors.white24,
              circularStrokeCap: CircularStrokeCap.round,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    "Nivel $level",
                    style: const TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () async {
                      double? newProgress;
                      if (title == "Mod. Lectura") {
                        newProgress = await Navigator.push<double>(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => LecturaExerciseScreen(
                                  initialProgress: progress,
                                ),
                          ),
                        );
                      } else if (title == "Mod. Ortografía") {
                        newProgress = await Navigator.push<double>(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => OrtografiaExerciseScreen(
                                  initialProgress: progress,
                                ),
                          ),
                        );
                      }
                      if (newProgress != null) {
                        await _updateProgress(progressKey, newProgress);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE0A307),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "Completar ejercicio",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
