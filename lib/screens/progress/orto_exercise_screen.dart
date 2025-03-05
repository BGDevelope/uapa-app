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

  @override
  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    int completedCount = (widget.initialProgress * 100).round();

    _exerciseCompletion = List<bool>.generate(
      100,
      (index) => index < completedCount,
    );

    _isUnlocked = List<bool>.generate(
      100,
      (index) => index == 0 || _exerciseCompletion[index - 1],
    );

    // 🔹 Inicializar el mapa para almacenar estrellas de cada nivel
    _levelStars = {}; // Aseguramos que está inicializado antes de usarse

    // 🔹 Encontrar el primer nivel no completado y desbloqueado
    _nextLevel = _exerciseCompletion.indexWhere((completed) => !completed);
    if (_nextLevel == -1) _nextLevel = 0;

    // 🔹 Desplazar automáticamente al nivel que debe completarse
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToLevel(_nextLevel);
    });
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
      if (data != null && data.containsKey("stars")) {
        Map<String, dynamic> starsMap = data["stars"];
        _levelStars = starsMap.map(
          (key, value) => MapEntry(int.parse(key), value),
        );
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
          color: index < stars ? Colors.amber : Colors.grey.withOpacity(0.5),
          size: 20,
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

    if (finalScore != null) {
      int stars = _calculateStars(finalScore); // Calcular estrellas obtenidas
      _saveStars(index + 1, stars); // Guardar estrellas en Firebase

      if (finalScore >= 70) {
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

  /// 🔹 Calcula las estrellas obtenidas según el puntaje
  int _calculateStars(double score) {
    if (score >= 95) return 3; // ⭐⭐⭐
    if (score >= 80) return 2; // ⭐⭐
    if (score >= 70) return 1; // ⭐
    return 0; // ❌
  }

  /// 🔹 Guarda las estrellas en Firebase
  Future<void> _saveStars(int level, int stars) async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('test_results')
        .doc(user.uid)
        .set({
          "stars": {level.toString(): stars},
        }, SetOptions(merge: true));

    setState(() {
      _levelStars[level] = stars; // Actualizar mapa local de estrellas
    });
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
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  Text(
                    'Progreso: ${(_exerciseCompletion.where((e) => e).length)} niveles completados',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: _exerciseCompletion.where((e) => e).length / 100.0,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color.fromARGB(255, 236, 155, 41),
                      ),
                      minHeight: 14,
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
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: 100,
                itemBuilder: (context, index) {
                  bool completed = _exerciseCompletion[index];
                  bool unlocked = _isUnlocked[index];

                  return GestureDetector(
                    onTap: () => _startExercise(index),
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                completed
                                    ? const Color(0xFF21BF73)
                                    : unlocked
                                    ? (index == _nextLevel
                                        ? Colors.white
                                        : Colors.white.withOpacity(0.9))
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
                                fontSize: 18,
                                color:
                                    completed
                                        ? Colors.white
                                        : unlocked
                                        ? Colors.black87
                                        : Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        Positioned(top: 8, child: _getStarsForLevel(index + 1)),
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
