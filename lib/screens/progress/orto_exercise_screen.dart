import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uapa_app/screens/progress/mod-orto/orto_quiz_screen.dart';

class OrtografiaExerciseScreen extends StatefulWidget {
  final double initialProgress;

  const OrtografiaExerciseScreen({Key? key, required this.initialProgress})
    : super(key: key);

  @override
  _OrtografiaExerciseScreenState createState() =>
      _OrtografiaExerciseScreenState();
}

class _OrtografiaExerciseScreenState extends State<OrtografiaExerciseScreen> {
  late List<bool> _exerciseCompletion;
  late List<bool> _isUnlocked;
  late Map<int, int> _levelStars; // ⭐ Mapa para almacenar estrellas por nivel
  late ScrollController _scrollController;
  int _nextLevel = 0;
  double ortografiaProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _levelStars = {}; // ✅ Inicializar mapa vacío

    _exerciseCompletion = List<bool>.filled(100, false);
    _isUnlocked = List<bool>.filled(100, false);
    _isUnlocked[0] = true; // ✅ El primer nivel siempre está desbloqueado

    _loadUserProgress(); // ✅ Cargar progreso desde Firebase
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
        if (data.containsKey("stars")) {
          Map<String, dynamic> starsMap = data["stars"];
          _levelStars = starsMap.map(
            (key, value) => MapEntry(int.parse(key), value),
          );
        }

        // Cargar niveles completados
        if (data.containsKey("completed_levels")) {
          List<dynamic> completed = data["completed_levels"];
          for (var level in completed) {
            int levelIndex = int.tryParse(level.toString()) ?? -1;
            if (levelIndex >= 1 && levelIndex <= 100) {
              _exerciseCompletion[levelIndex - 1] = true;
              if (levelIndex < 100) {
                _isUnlocked[levelIndex] =
                    true; // ✅ Desbloquear el siguiente nivel
              }
            }
          }
        }
        // ✅ Cargar ortografia_progress
        if (data.containsKey("ortografia_progress")) {
          setState(() {
            ortografiaProgress =
                (data["ortografia_progress"] ?? 0.0).toDouble();
          });
        }
      }
    }
    setState(() {});
  }

  /// 🔹 Muestra las estrellas obtenidas para cada nivel
  Widget _getStarsForLevel(int level) {
    int stars = _levelStars[level] ?? 0; // Si no hay estrellas, mostrar 0

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        3,
        (index) => Icon(
          Icons.star,
          color:
              index < stars
                  ? const Color.fromARGB(255, 228, 173, 5)
                  : Colors.grey.withOpacity(0.5),
          size: 14,
        ),
      ),
    );
  }

  /// 🔹 Función para hacer scroll hasta el nivel a ejecutar
  void _scrollToLevel(int levelIndex) {
    double rowHeight = 80.0; // Altura aproximada de cada fila en el grid
    double scrollOffset = (levelIndex ~/ 5) * rowHeight;

    _scrollController.animateTo(
      scrollOffset,
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
    );
  }

  /// 🔹 Función para iniciar el ejercicio
  Future<void> _startExercise(int index) async {
    if (!_isUnlocked[index]) return;

    final double? finalScore = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OrtografiaQuizScreen(level: index + 1)),
    );

    if (finalScore != null && mounted) {
      // 🔹 Asegurar que el widget sigue montado
      int stars = _calculateStars(finalScore);
      _saveStars(index + 1, stars);

      if (finalScore >= 70) {
        if (mounted) {
          // 🔹 Segunda verificación antes de actualizar el estado
          setState(() {
            _exerciseCompletion[index] = true;
            if (index < 99) {
              _isUnlocked[index + 1] = true;
              _nextLevel = index + 1;
              _scrollToLevel(_nextLevel);
            }
          });
        }
      }
    }
  }

  /// 🔹 Calcula las estrellas obtenidas según el puntaje
  int _calculateStars(double score) {
    if (score >= 95) return 3; // ⭐⭐⭐
    if (score >= 80) return 2; // ⭐⭐
    if (score >= 70) return 1; // ⭐
    return 0; // ❌
  }

  /// 🔹 Guarda las estrellas en Firebase
  /// 🔹 Guarda las estrellas en Firebase SOLO si el usuario mejora su puntuación
  Future<void> _saveStars(int level, int newStars) async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // 🔹 Obtener la cantidad de estrellas previamente obtenidas (si existen)
    int previousStars = _levelStars[level] ?? 0;

    // 🔹 Solo actualizar si la nueva puntuación supera la anterior
    if (newStars > previousStars) {
      double progress =
          level / 100.0; // 🔹 Calcula el progreso basado en niveles completados

      print(
        "Guardando progreso en Firebase: Nivel $level, Progreso: $progress, Estrellas: $newStars",
      );

      await FirebaseFirestore.instance
          .collection('test_results')
          .doc(user.uid)
          .set({
            "stars": {
              level.toString(): newStars,
            }, // 🔹 Guardar nuevas estrellas solo si son mayores
            "completed_levels": FieldValue.arrayUnion([
              level.toString(),
            ]), // 🔹 Registrar nivel completado
            "ortografia_progress": progress, // 🔹 Guardar progreso general
          }, SetOptions(merge: true));

      setState(() {
        _levelStars[level] =
            newStars; // 🔹 Actualizar el estado con las nuevas estrellas
        _exerciseCompletion[level - 1] =
            true; // 🔹 Marcar el nivel como completado
        if (level < 100) {
          _isUnlocked[level] = true; // 🔹 Desbloquear el siguiente nivel
        }
      });

      // 🔹 Recargar progreso después de actualizar
      _loadUserProgress();
    } else {
      print("⏳ No se actualiza: Manteniendo las $previousStars estrellas.");
    }
  }

  /// 🔹 Construcción de la interfaz
  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final bool isSmallScreen = screenSize.width < 360;
    final double gridPadding = screenSize.width * 0.04;
    final double fontSize = screenSize.width * 0.04;
    final int crossAxisCount = isSmallScreen ? 4 : 5;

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
          margin: EdgeInsets.all(screenSize.width * 0.02),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Text(
          'Ejercicios de Ortografía',
          style: TextStyle(
            fontSize: screenSize.width * 0.06,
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
              Container(
                margin: EdgeInsets.fromLTRB(
                  gridPadding,
                  screenSize.height * 0.02,
                  gridPadding,
                  screenSize.height * 0.03,
                ),
                padding: EdgeInsets.all(screenSize.width * 0.05),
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
                              padding: EdgeInsets.all(screenSize.width * 0.025),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE0A307).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.trending_up,
                                color: const Color(0xFFE0A307),
                                size: screenSize.width * 0.06,
                              ),
                            ),
                            SizedBox(width: screenSize.width * 0.03),
                            Text(
                              'Tu Progreso',
                              style: TextStyle(
                                fontSize: fontSize * 1.2,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${(_exerciseCompletion.where((e) => e).length / 100 * 100).toInt()}%',
                          style: TextStyle(
                            fontSize: fontSize * 1.2,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFE0A307),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenSize.height * 0.02),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value:
                            _exerciseCompletion.where((e) => e).length / 100.0,
                        backgroundColor: Colors.white.withOpacity(0.1),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFFE0A307),
                        ),
                        minHeight: screenSize.height * 0.01,
                      ),
                    ),
                    SizedBox(height: screenSize.height * 0.02),
                    Text(
                      '${_exerciseCompletion.where((e) => e).length} de 100 niveles completados',
                      style: TextStyle(
                        fontSize: fontSize,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: gridPadding),
                  child: GridView.builder(
                    controller: _scrollController,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: isSmallScreen ? 0.85 : 0.88,
                      crossAxisSpacing: screenSize.width * 0.03,
                      mainAxisSpacing: screenSize.height * 0.02,
                    ),
                    itemCount: 100,
                    itemBuilder: (context, index) {
                      bool completed = _exerciseCompletion[index];
                      bool unlocked = _isUnlocked[index];
                      int stars = _levelStars[index + 1] ?? 0;

                      return GestureDetector(
                        onTap: unlocked ? () => _startExercise(index) : null,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            vertical: screenSize.height * 0.01,
                            horizontal: screenSize.width * 0.02,
                          ),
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
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    fontSize: screenSize.width * 0.045,
                                    fontWeight: FontWeight.bold,
                                    color:
                                        completed
                                            ? const Color(0xFF2ECC71)
                                            : unlocked
                                            ? Colors.white
                                            : Colors.white.withOpacity(0.3),
                                  ),
                                ),
                                SizedBox(height: screenSize.height * 0.005),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(
                                    3,
                                    (starIndex) => Icon(
                                      Icons.star,
                                      size: screenSize.width * 0.035,
                                      color:
                                          starIndex < stars
                                              ? const Color(0xFFE0A307)
                                              : Colors.white.withOpacity(0.1),
                                    ),
                                  ),
                                ),
                                if (!unlocked) ...[
                                  SizedBox(height: screenSize.height * 0.005),
                                  Icon(
                                    Icons.lock,
                                    size: screenSize.width * 0.035,
                                    color: Colors.white38,
                                  ),
                                ],
                              ],
                            ),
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
