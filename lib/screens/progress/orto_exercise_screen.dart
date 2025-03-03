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
  /// Marca cuáles ejercicios están completados
  late List<bool> _exerciseCompletion;

  /// Controla qué niveles están habilitados (desbloqueados)
  late List<bool> _isUnlocked;

  /// Almacena los resultados obtenidos para cada nivel (clave: nivel, valor: resultado)
  Map<int, Map<String, dynamic>> _levelResults = {};

  @override
  void initState() {
    super.initState();
    int completedCount = (widget.initialProgress * 100).round();

    _exerciseCompletion = List<bool>.generate(
      100,
      (index) => index < completedCount,
    );

    _isUnlocked = List<bool>.generate(
      100,
      (index) => index == 0 || _exerciseCompletion[index - 1],
    );
  }

  /// Acción al pulsar sobre un ejercicio
  Future<void> _toggleExercise(int index) async {
    // Si no está desbloqueado, no hace nada
    if (!_isUnlocked[index]) return;

    // Navega a la pantalla de quiz y espera la puntuación final
    final double? finalScore = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => OrtografiaQuizScreen(level: index + 1)),
    );

    // Solo marcamos como completado si la puntuación fue 100%
    if (finalScore != null && finalScore == 100) {
      setState(() {
        _exerciseCompletion[index] = true;
        // Desbloquear el siguiente nivel si existe
        if (index < 99) {
          _isUnlocked[index + 1] = true;
        }
      });
    }
  }

  /// Porcentaje completado (0.0 a 1.0)
  double get _progress {
    return _exerciseCompletion.where((e) => e).length / 100.0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar con fondo degradado y sin sombra
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF022B3A), // Azul oscuro elegante
                const Color(0xFF063B54), // Azul más claro para resaltar
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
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
            shadows: [
              Shadow(
                color: Colors.black45,
                blurRadius: 5,
                offset: Offset(1, 2),
              ),
            ],
          ),
        ),
        centerTitle: true,
      ),

      // Cuerpo con gradiente
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [const Color(0xFF063B54), Color.fromARGB(255, 3, 62, 73)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Indicador de progreso
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black45.withOpacity(0.2),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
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

            // Grid de 100 ejercicios
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5, // 5 columnas
                  childAspectRatio: 1,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: 100,
                itemBuilder: (context, index) {
                  bool completed = _exerciseCompletion[index];
                  bool unlocked = _isUnlocked[index];

                  return GestureDetector(
                    onTap: () => _toggleExercise(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            completed
                                ? const Color(
                                  0xFF21BF73,
                                ) // Verde si está completado
                                : unlocked
                                ? Colors.white.withOpacity(0.9) // Desbloqueado
                                : Colors.grey.withOpacity(0.5), // Bloqueado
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
                                    ? Colors.black87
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
