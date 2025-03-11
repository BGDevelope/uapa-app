import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:uapa_app/firebase/services/openai/api_openai.dart';
import 'dart:convert';

class DesafiosApp extends StatefulWidget {
  @override
  _DesafioAppState createState() => _DesafioAppState();
}

class _DesafioAppState extends State<DesafiosApp> {
  List<dynamic> data = [];
  List<dynamic> headersData = [];
  int couter = 0;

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
    setState(() {
      result = decodeText(
        result.replaceAll('```json', '').replaceAll('```', ''),
      );

      data = jsonDecode(result);
      headersData = data[couter]['descripcion'].split(':');
    });
  }

  void nextChallenge() {
    setState(() {
      couter++;
      headersData = data[couter]['descripcion'].split(':');
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      home: Scaffold(
        appBar: AppBar(
          title: Text(
            'Desafío del Día',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          backgroundColor: const Color(0xFF082F49),
          centerTitle: true,
        ),
        backgroundColor: const Color(0xFF082F49),
        body: Padding(
          padding: EdgeInsets.all(16.0),
          child:
              data.length < 1
                  ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Lottie.asset(
                        'assets/animations/loaderChallenge.json',
                        width: 120,
                        height: 120,
                      ),
                      const SizedBox(height: 15),
                      const Text(
                        "Buscando...",
                        style: TextStyle(
                          color: Color.fromARGB(255, 255, 255, 255),
                          fontSize: 18,
                        ),
                      ),
                    ],
                  )
                  : Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        headersData[0],
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 20),
                      Container(
                        width: 350,
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(
                            255,
                            47,
                            73,
                            160,
                          ).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          headersData[1],
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 20, color: Colors.white),
                        ),
                      ),
                      SizedBox(height: 40),
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => nextChallenge(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(
                              255,
                              245,
                              146,
                              16,
                            ),
                            foregroundColor: const Color.fromARGB(
                              255,
                              255,
                              255,
                              255,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            data[couter]['options'][0],
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 10),
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => nextChallenge(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(
                              255,
                              245,
                              146,
                              16,
                            ),
                            foregroundColor: const Color.fromARGB(
                              255,
                              255,
                              255,
                              255,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            data[couter]['options'][1],
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 10),
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => nextChallenge(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(
                              255,
                              245,
                              146,
                              16,
                            ),
                            foregroundColor: const Color.fromARGB(
                              255,
                              255,
                              255,
                              255,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            data[couter]['options'][2],
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 20),

                      ElevatedButton(
                        onPressed: () {},
                        child: Text('Abandonar Desafio'),
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
        ),
      ),
    );
  }
}
