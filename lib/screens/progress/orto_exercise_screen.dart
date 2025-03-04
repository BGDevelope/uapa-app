import 'package:flutter/material.dart';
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
  late ScrollController _scrollController; // 🔹 ScrollController agregado
  int _nextLevel = 0; //  Nivel siguiente a completar

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController(); // Inicializa el ScrollController

    int completedCount = (widget.initialProgress * 100).round();

    _exerciseCompletion = List<bool>.generate(
      100,
      (index) => index < completedCount,
    );

    _isUnlocked = List<bool>.generate(
      100,
      (index) => index == 0 || _exerciseCompletion[index - 1],
    );

    //  Encontrar el primer nivel no completado y desbloqueado
    _nextLevel = _exerciseCompletion.indexWhere((completed) => !completed);
    if (_nextLevel == -1) _nextLevel = 0;

    // Desplazar automáticamente al nivel que debe completarse
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToLevel(_nextLevel);
    });
  }

  /// 🔹 Función para hacer scroll hasta el nivel a ejecutar
  void _scrollToLevel(int levelIndex) {
    double rowHeight = 80.0; // Altura aproximada de cada fila
    double scrollOffset = (levelIndex ~/ 5) * rowHeight;

    _scrollController.animateTo(
      scrollOffset,
      duration: Duration(milliseconds: 600),
      curve: Curves.easeInOut,
    );
  }

  /// 🔹 Función para iniciar el ejercicio
  /// 🔹 Función para iniciar el ejercicio
  Future<void> _startExercise(int index) async {
    if (!_isUnlocked[index]) return;

    final double? finalScore = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OrtografiaQuizScreen(level: index + 1)),
    );

    if (finalScore != null && finalScore >= 70) {
      // ✔ Solo se completa si el puntaje es 70% o más
      setState(() {
        _exerciseCompletion[index] = true;
        if (index < 99) {
          _isUnlocked[index + 1] = true;
          _nextLevel = index + 1;
          _scrollToLevel(_nextLevel); //  Actualiza el scroll al nuevo nivel
        }
      });
    }
  }

  /// 🔹 Porcentaje completado
  double get _progress {
    return _exerciseCompletion.where((e) => e).length / 100.0;
  }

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
                    'Progreso: ${(_progress * 100).toStringAsFixed(0)}%',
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
                      value: _progress,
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

            //  Grid de 100 ejercicios con scroll automático
            Expanded(
              child: GridView.builder(
                controller: _scrollController, // 🔹 Asigna el controlador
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
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            completed
                                ? const Color(
                                  0xFF21BF73,
                                ) // ✅ Verde si está completado
                                : unlocked
                                ? (index == _nextLevel
                                    ? Color.fromARGB(
                                      255,
                                      255,
                                      255,
                                      255,
                                    ) //  Amarillo para resaltar el nivel activo
                                    : Colors.white.withOpacity(
                                      0.9,
                                    )) // 🔓 Normal si está desbloqueado
                                : Colors.grey.withOpacity(
                                  0.5,
                                ), // 🚫 Gris si está bloqueado
                        border: Border.all(
                          color:
                              completed
                                  ? Colors.transparent
                                  : unlocked
                                  ? Colors.black26
                                  : Colors.grey,
                          width: 2,
                        ),
                        boxShadow:
                            completed
                                ? [
                                  BoxShadow(
                                    color: Colors.green.withOpacity(0.5),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                    offset: Offset(0, 3),
                                  ),
                                ]
                                : [],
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
                                    ? (index == _nextLevel
                                        ? Colors.black
                                        : Colors.black87)
                                    : Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
