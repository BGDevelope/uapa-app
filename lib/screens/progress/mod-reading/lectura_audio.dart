import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uapa_app/firebase/services/openai/api_openai.dart';

class LecturaAudioScreen extends StatefulWidget {
  final int level;

  const LecturaAudioScreen({Key? key, required this.level}) : super(key: key);

  @override
  _LecturaAudioScreenState createState() => _LecturaAudioScreenState();
}

class _LecturaAudioScreenState extends State<LecturaAudioScreen> {
  String? _audioUrl;
  String? _question;
  List<String> _options = [];
  String? _correctAnswer;
  bool _isLoading = true;
  bool _answered = false;
  int _score = 0;

  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _loadAudioExercise();
  }

  Future<void> _loadAudioExercise() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // Llamamos a OpenAI para obtener un ejercicio de audio
    String response = await assistentIA(
      '/audioExercise',
      widget.level.toString(),
      [],
    );

    if (response.isEmpty) {
      print("Error: La respuesta está vacía.");
      return;
    }

    try {
      Map<String, dynamic> jsonData = jsonDecode(response);

      setState(() {
        _audioUrl = jsonData["audioUrl"];
        _question = jsonData["question"];
        _options = List<String>.from(jsonData["options"]);
        _correctAnswer = jsonData["correctAnswer"];
        _isLoading = false;
      });
    } catch (e) {
      print("Error al procesar el JSON: $e");
    }
  }

  void _playAudio() {
    if (_audioUrl != null) {
      _audioPlayer.play(UrlSource(_audioUrl!));
    }
  }

  void _checkAnswer(String selectedOption) {
    if (_answered) return;

    bool isCorrect = selectedOption == _correctAnswer;
    setState(() {
      _answered = true;
      if (isCorrect) _score += 10;
    });

    _saveProgress(isCorrect);
  }

  Future<void> _saveProgress(bool correct) async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    int stars =
        (_score >= 10)
            ? 3
            : (_score >= 5)
            ? 2
            : 1;

    DocumentReference userRef = FirebaseFirestore.instance
        .collection('test_results')
        .doc(user.uid);

    await userRef.set({
      "stars_audio": {widget.level.toString(): stars},
      "completed_levels_audio": FieldValue.arrayUnion([
        widget.level.toString(),
      ]),
      "audio_progress": widget.level / 100.0,
    }, SetOptions(merge: true));

    // Volver a la pantalla anterior después de 2 segundos
    Future.delayed(const Duration(seconds: 2), () {
      Navigator.pop(context, _score.toDouble());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Ejercicio de Audio - Nivel ${widget.level}")),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Column(
                children: [
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _playAudio,
                    child: const Text("🎧 Escuchar Audio"),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _question ?? "Pregunta no disponible",
                    style: const TextStyle(fontSize: 20),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  ..._options.map((option) {
                    return ElevatedButton(
                      onPressed: () => _checkAnswer(option),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            _answered
                                ? (option == _correctAnswer
                                    ? Colors.green
                                    : Colors.red)
                                : Colors.blueAccent,
                      ),
                      child: Text(option),
                    );
                  }).toList(),
                  const SizedBox(height: 20),
                  if (_answered)
                    Text(
                      _score >= 10 ? "✅ ¡Correcto!" : "❌ Incorrecto",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: _score >= 10 ? Colors.green : Colors.red,
                      ),
                    ),
                ],
              ),
    );
  }
}
