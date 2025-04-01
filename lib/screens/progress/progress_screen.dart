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

    // Map intermediate levels to Básico
    if (cleanedLevel == 'básico' ||
        cleanedLevel == 'intermedio' ||
        cleanedLevel == 'intermedio superior') {
      return 'Básico';
    }

    // Map advanced levels to Intermedio
    if (cleanedLevel == 'avanzado' || cleanedLevel == 'avanzado superior') {
      return 'Intermedio';
    }

    if (cleanedLevel == 'experto' || cleanedLevel == 'experto superior') {
      return 'Avanzado';
    }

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
    Widget _buildFeatureCard({
      required String title,
      required String description,
      required IconData icon,
      required VoidCallback onTap,
    }) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF0E3A5B),
                    const Color(0xFF0E3A5B).withOpacity(0.9),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.1)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0A307).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: const Color(0xFFE0A307), size: 24),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.7),
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: Colors.white.withOpacity(0.3),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    double totalProgress = (lecturaProgress + ortografiaProgress) / 2;
    String motivationalMessage = _getMotivationalMessage(totalProgress);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF082F49),
              const Color(0xFF0E3A5B).withOpacity(0.95),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child:
              isLoading
                  ? Center(
                    child: CircularProgressIndicator(
                      color: const Color(0xFFE0A307),
                      backgroundColor: Colors.white.withOpacity(0.1),
                    ),
                  )
                  : CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Container(
                          margin: const EdgeInsets.all(20),
                          padding: const EdgeInsets.all(25),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.1),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                motivationalMessage,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 25),
                              CircularPercentIndicator(
                                radius: 70.0,
                                lineWidth: 12.0,
                                percent: totalProgress,
                                center: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      "${(totalProgress * 100).toStringAsFixed(0)}%",
                                      style: const TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFE0A307),
                                      ),
                                    ),
                                    Text(
                                      "Progreso Total",
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.white.withOpacity(0.7),
                                      ),
                                    ),
                                  ],
                                ),
                                progressColor: const Color(0xFFE0A307),
                                backgroundColor: Colors.white.withOpacity(0.1),
                                circularStrokeCap: CircularStrokeCap.round,
                                animation: true,
                                animationDuration: 1500,
                              ),
                            ],
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 10,
                          ),
                          child: Text(
                            "Módulos de Aprendizaje",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withOpacity(0.9),
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                      SliverList(
                        delegate: SliverChildListDelegate([
                          _buildModuleCard(
                            title: "Módulo de Lectura",
                            progress: lecturaProgress,
                            level: lecturaLevel,
                            progressKey: 'lectura_progress',
                            icon: Icons.menu_book_rounded,
                          ),
                          const SizedBox(height: 20),
                          _buildModuleCard(
                            title: "Módulo de Ortografía",
                            progress: ortografiaProgress,
                            level: ortografiaLevel,
                            progressKey: 'ortografia_progress',
                            icon: Icons.spellcheck_rounded,
                          ),
                          const SizedBox(height: 30),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            child: Text(
                              "Herramientas Adicionales",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withOpacity(0.9),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          _buildFeatureCard(
                            title: "Diccionario",
                            description:
                                "Consulta términos y mejora tu vocabulario",
                            icon: Icons.menu_book_rounded,
                            onTap:
                                () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => DiccionarioScreen(),
                                  ),
                                ),
                          ),
                          const SizedBox(height: 20),
                          _buildFeatureCard(
                            title: "Modo Desafío",
                            description: "Pon a prueba tus habilidades",
                            icon: Icons.bolt_rounded,
                            onTap:
                                () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => DesafiosApp(),
                                  ),
                                ),
                          ),
                          const SizedBox(height: 30),
                        ]),
                      ),
                    ],
                  ),
        ),
      ),
    );
  }

  Widget _buildModuleCard({
    required String title,
    required double progress,
    required String level,
    required String progressKey,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF0E3A5B),
            const Color(0xFF0E3A5B).withOpacity(0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0A307).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: const Color(0xFFE0A307), size: 24),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Nivel $level",
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.7),
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
              CircularPercentIndicator(
                radius: 25.0,
                lineWidth: 5.0,
                percent: progress,
                center: Text(
                  "${(progress * 100).toStringAsFixed(0)}%",
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE0A307),
                  ),
                ),
                progressColor: const Color(0xFFE0A307),
                backgroundColor: Colors.white.withOpacity(0.1),
                circularStrokeCap: CircularStrokeCap.round,
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                double? newProgress;
                if (title == "Módulo de Lectura") {
                  newProgress = await Navigator.push<double>(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) =>
                              LecturaExerciseScreen(initialProgress: progress),
                    ),
                  );
                } else if (title == "Módulo de Ortografía") {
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
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                "Iniciar ejercicio",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
