import 'dart:convert';
import 'package:lottie/lottie.dart';
import 'package:flutter/material.dart';
import 'package:flutter/material.dart';
import 'package:uapa_app/screens/home_screen.dart';
import 'package:uapa_app/firebase/services/openai/api_openai.dart';

class DesafiosApp extends StatefulWidget {
  @override
  _DesafioAppState createState() => _DesafioAppState();
}

class _DesafioAppState extends State<DesafiosApp> {
  List<dynamic> data = [];
  List<dynamic> headersData = [];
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
      result = decodeText(
        result.replaceAll('```json', '').replaceAll('```', ''),
      );
      data = jsonDecode(result);
      headersData = data[counter]['descripcion'].split(':');
    });
  }

  void answerQuestion(String answer) {
    selectedAnswers.add(answer);

    if (answer == data[counter]['correctAnswer']) {
      correctAnswers++;
    }

    if (counter < totalPreguntas - 1) {
      setState(() {
        counter++;
        headersData = data[counter]['descripcion'].split(':');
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
    double progress = (counter + 1) / totalPreguntas;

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
            // Barra de progreso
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

            // Carga de preguntas
            Expanded(
              child:
                  data.isEmpty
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
                              headersData[0],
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
                                headersData[1],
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

            // Botón "Abandonar Desafío"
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
// Asegúrate de importar la pantalla de inicio
// import 'package:flutter/material.dart';

class ResultScreen extends StatelessWidget {
  final int correctAnswers;
  final int totalPreguntas;
  final List<String> selectedAnswers;
  final List<dynamic> data;

  const ResultScreen({
    required this.correctAnswers,
    required this.totalPreguntas,
    required this.selectedAnswers,
    required this.data,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 3, 62, 73),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 🔹 Encabezado con Gradiente y Mejor Diseño
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 25),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF063B54), Color.fromARGB(255, 3, 62, 73)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(25),
                  bottomRight: Radius.circular(25),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    "Resultados del Desafío",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Puntuación: $correctAnswers / $totalPreguntas",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // 🔹 Lista de respuestas con mejor formato y animación
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: data.length,
                itemBuilder: (context, index) {
                  bool isCorrect =
                      selectedAnswers[index] == data[index]['correctAnswer'];

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color:
                          isCorrect
                              ? Colors.green.shade800.withOpacity(0.9)
                              : Colors.red.shade800.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 5,
                          offset: const Offset(2, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            data[index]['descripcion'],
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Tu respuesta: ${selectedAnswers[index]}",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color:
                                  isCorrect
                                      ? Colors.greenAccent
                                      : Colors.orangeAccent,
                            ),
                          ),
                          Text(
                            "Correcta: ${data[index]['correctAnswer']}",
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.greenAccent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            // 🔹 Botón de Volver con efecto más atractivo
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: ElevatedButton(
                onPressed: () {
                  // 🔹 Volver a la pantalla principal con animación
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 196, 155, 7),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 40,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 6,
                  shadowColor: const Color.fromARGB(255, 255, 26, 1),
                ),
                child: const Text(
                  "Volver al Inicio",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
