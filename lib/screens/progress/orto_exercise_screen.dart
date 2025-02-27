import 'package:flutter/material.dart';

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

  @override
  void initState() {
    super.initState();
    int completedCount = (widget.initialProgress * 100).round();
    _exerciseCompletion = List<bool>.generate(
      100,
      (index) => index < completedCount,
    );
  }

  void _toggleExercise(int index) {
    setState(() {
      _exerciseCompletion[index] = !_exerciseCompletion[index];
    });
  }

  double get _progress {
    return _exerciseCompletion.where((e) => e).length / 100.0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor:
            Colors.transparent, // Fondo transparente para el degradado
        elevation: 0, // Eliminamos la sombra original
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF022B3A), // Azul oscuro elegante
                Color.fromARGB(255, 3, 67, 80), // Azul más claro para resaltar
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
          onPressed: () {
            Navigator.pop(context);
          },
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

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF022B3A), Color.fromARGB(255, 3, 62, 73)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Indicador de progreso elegante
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
                  return GestureDetector(
                    onTap: () => _toggleExercise(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            completed
                                ? const Color(0xFF21BF73) // Verde elegante
                                : Colors.white.withOpacity(0.9),
                        border: Border.all(
                          color:
                              completed ? Colors.transparent : Colors.black26,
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
                            color: completed ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // Botón para terminar y guardar progreso
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, _progress);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Color.fromARGB(255, 204, 122, 7),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 14,
                ),
                elevation: 5,
              ),
              child: const Text(
                'Terminar y guardar progreso',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
