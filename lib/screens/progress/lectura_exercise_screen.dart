import 'package:flutter/material.dart';

class LecturaExerciseScreen extends StatefulWidget {
  final double initialProgress;

  const LecturaExerciseScreen({Key? key, required this.initialProgress})
    : super(key: key);

  @override
  _LecturaExerciseScreenState createState() => _LecturaExerciseScreenState();
}

class _LecturaExerciseScreenState extends State<LecturaExerciseScreen> {
  late double _localProgress;

  @override
  void initState() {
    super.initState();
    // Recibimos el progreso actual del módulo Lectura
    _localProgress = widget.initialProgress;
  }

  void _completarParteEjercicio() {
    // Simulamos que avanza 0.1 al completar algo
    setState(() {
      _localProgress = (_localProgress + 0.1).clamp(0.0, 1.0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ejercicio de Lectura')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              'Progreso local: ${(_localProgress * 100).toStringAsFixed(0)}%',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _completarParteEjercicio,
              child: const Text('Completar parte del ejercicio'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Al presionar este botón, regresamos a la pantalla anterior
                // devolviendo el progreso actualizado.
                Navigator.pop(context, _localProgress);
              },
              child: const Text('Terminar y guardar progreso'),
            ),
          ],
        ),
      ),
    );
  }
}
