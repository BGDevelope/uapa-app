import 'dart:convert';
import 'package:lottie/lottie.dart';
import 'package:flutter/material.dart';
import 'package:uapa_app/firebase/services/openai/api_openai.dart';
import 'package:uapa_app/screens/progress/mod-challenge/results_challenge.dart';

class DesafiosApp extends StatefulWidget {
  const DesafiosApp({super.key});

  @override
  _DesafioAppState createState() => _DesafioAppState();
}

class _DesafioAppState extends State<DesafiosApp> {
  List<dynamic> data = [];
  List<String> headersData = [];
  int counter = 0;
  final int totalPreguntas = 10;
  int correctAnswers = 0;
  List<String> selectedAnswers = [];

  @override
  void initState() {
    super.initState();
    getChallenges();
  }

  String decodeText(String text) {
    return utf8.decode(utf8.encode(text));
  }

  void getChallenges() async {
    String result = await assistentIA('/challenge', 'argument', []);

    if (!mounted)
      return; // Verifica si el widget sigue en el árbol antes de llamar a setState

    setState(() {
      try {
        result = decodeText(
          result.replaceAll('```json', '').replaceAll('```', ''),
        );

        List<dynamic> tempData = jsonDecode(result);

        if (tempData.isNotEmpty) {
          data = tempData;
          headersData = data[counter]['descripcion']?.split(':') ?? [];
        } else {
          data = [];
          headersData = [];
        }
      } catch (e) {
        print("Error parsing JSON: $e");
        data = [];
        headersData = [];
      }
    });
  }

  void answerQuestion(String answer) {
    selectedAnswers.add(answer);

    if (data.isNotEmpty &&
        counter < data.length &&
        answer == data[counter]['correctAnswer']) {
      correctAnswers++;
    }

    if (counter < totalPreguntas - 1 && counter < data.length - 1) {
      setState(() {
        counter++;
        headersData = data[counter]['descripcion']?.split(':') ?? [];
      });
    } else {
      // Ir a la pantalla de resultados
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (context) => ResultScreen(
                correctAnswers: correctAnswers,
                totalPreguntas: totalPreguntas,
                selectedAnswers: selectedAnswers,
                data: data,
              ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    double progress = data.isNotEmpty ? (counter + 1) / totalPreguntas : 0;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Desafío del Día',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: const Color(0xFF063B54),
          centerTitle: true,
          elevation: 5,
        ),
        backgroundColor: const Color(0xFF063B54),
        body: Column(
          children: [
            if (data.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                  horizontal: 16,
                ),
                child: Column(
                  children: [
                    Text(
                      'Pregunta ${counter + 1} de $totalPreguntas',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Stack(
                      children: [
                        Container(
                          width: double.infinity,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          width: MediaQuery.of(context).size.width * progress,
                          height: 12,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Colors.greenAccent, Colors.green],
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            Expanded(
              child:
                  data.isEmpty || counter >= data.length
                      ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Lottie.asset(
                              'assets/animations/loaderChallenge.json',
                              width: 140,
                              height: 140,
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              "Buscando desafío...",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      )
                      : Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              headersData.isNotEmpty
                                  ? headersData[0]
                                  : "Sin datos",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 22,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            Container(
                              padding: const EdgeInsets.all(16),
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.blueGrey.shade900.withOpacity(
                                  0.5,
                                ),
                                borderRadius: BorderRadius.circular(15),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                headersData.length > 1
                                    ? headersData[1]
                                    : "Sin descripción",
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                            const SizedBox(height: 30),
                            _buildOptionButton(data[counter]['options'][0]),
                            const SizedBox(height: 10),
                            _buildOptionButton(data[counter]['options'][1]),
                            const SizedBox(height: 10),
                            _buildOptionButton(data[counter]['options'][2]),
                          ],
                        ),
                      ),
            ),

            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: _buildExitButton(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionButton(String text) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => answerQuestion(text),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.orangeAccent,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildExitButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 40,
        left: 16,
        right: 16,
      ), // 🔹 Lo subimos y lo hacemos más ancho
      child: SizedBox(
        width:
            double
                .infinity, // 🔹 Hace que el botón ocupe todo el ancho disponible
        child: ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop(); // 🔹 Volver al home
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 221, 21, 21),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              vertical: 16,
            ), // 🔹 Botón más alto
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                15,
              ), // 🔹 Bordes más redondeados
            ),
            elevation: 6, // 🔹 Sombra más pronunciada
          ),
          child: const Text(
            'ABANDONAR DESAFÍO',
            style: TextStyle(
              fontSize: 20, // 🔹 Fuente más grande
              fontWeight: FontWeight.bold,
              letterSpacing:
                  1.2, // 🔹 Espaciado entre letras para mejor visibilidad
            ),
          ),
        ),
      ),
    );
  }
}
