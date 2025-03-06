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
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF022B3A), Color(0xFF063B54)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: 28, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Ejercicios de Ortografía',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF063B54), Color.fromARGB(255, 3, 62, 73)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 🔵 Indicador de progreso
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(
                  0.05,
                ), // 🔹 Menos opacidad para un efecto más limpio
                borderRadius: BorderRadius.circular(12), // 🔹 Bordes más suaves
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.trending_up,
                        color: Colors.amberAccent,
                        size: 28,
                      ), // 🔹 Icono sutil
                      const SizedBox(width: 10),
                      Text(
                        'Progreso: ${(_exerciseCompletion.where((e) => e).length)} niveles',
                        style: const TextStyle(
                          fontSize: 18, // 🔹 Reducido para menos carga visual
                          fontWeight: FontWeight.w500,
                          color: Colors.white70, // 🔹 Color más sutil
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    width:
                        120, // 🔹 Ajustar el tamaño para un diseño más limpio
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        8,
                      ), // 🔹 Bordes más suaves
                      child: LinearProgressIndicator(
                        value:
                            _exerciseCompletion.where((e) => e).length / 100.0,
                        backgroundColor: Colors.white24,
                        valueColor: AlwaysStoppedAnimation(
                          const Color.fromARGB(
                            255,
                            88,
                            67,
                            39,
                          ).withOpacity(0.9), // 🔹 Color más vibrante
                        ),
                        minHeight: 8, // 🔹 Barra de progreso más delgada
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
                  crossAxisCount: 5, // 🔹 Cambia de 5 a 4 para mayor espacio
                  childAspectRatio: 1, // 🔹 Mantiene la proporción cuadrada
                  crossAxisSpacing: 10, // 🔹 Ajusta el espaciado entre niveles
                  mainAxisSpacing: 18, // 🔹 Espacio vertical entre filas
                ),
                itemCount: 100,
                itemBuilder: (context, index) {
                  bool completed = _exerciseCompletion[index];
                  bool unlocked = _isUnlocked[index];

                  return GestureDetector(
                    onTap: () => _startExercise(index),
                    child: Stack(
                      alignment:
                          Alignment.center, // 🔹 Centrar el contenido del nivel
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                completed
                                    ? const Color.fromARGB(66, 41, 251, 149)
                                    : unlocked
                                    ? (index == _nextLevel
                                        ? Colors.white
                                        : const Color.fromARGB(
                                          255,
                                          255,
                                          255,
                                          255,
                                        ).withOpacity(0.9))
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
                                fontSize: 22, // 🔹 Ajustar el tamaño del número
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
                          bottom:
                              7, // 🔹 Coloca las estrellas en la parte inferior
                          child: _getStarsForLevel(index + 1),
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
