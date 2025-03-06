import 'package:flutter/material.dart';
import 'package:uapa_app/screens/progress/mod-orto/orto_quiz_screen.dart';

class OrtografiaLevelScreen extends StatelessWidget {
  final int levelNumber;

  const OrtografiaLevelScreen({Key? key, required this.levelNumber})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueGrey[900],
        title: Text("Nivel $levelNumber"),
        centerTitle: true,
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => OrtografiaQuizScreen(level: levelNumber),
              ),
            );
          },
          child: const Text("Comenzar Evaluación"),
        ),
      ),
    );
  }
}
