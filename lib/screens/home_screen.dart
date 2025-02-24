import 'package:flutter/material.dart';
import 'package:uapa_app/screens/widget/progress_widget.dart';
import 'package:uapa_app/screens/widget/section_boton_widget.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Color.fromARGB(255, 6, 59, 84),
        toolbarHeight: 100,
        title: Row(
          children: [
            ClipOval(
              child: Image.asset(
                'assets/images/perfil.png',
                width: 70,
                height: 70,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(width: 10),
            Container(
              height: 60,
              width: 270,
              decoration: BoxDecoration(
                color: Color.fromARGB(255, 251, 192, 45),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  "Ambiorix De La Rosa",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      backgroundColor: Color.fromARGB(255, 6, 59, 84),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.only(left: 70),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ProgressCircule(
                      percentage: "60",
                      mode: "Mod. Ortografia",
                      level: "Intermedio",
                      rute: "/sections",
                    ),
                    Container(height: 60),
                    ProgressCircule(
                      percentage: "43",
                      mode: "Mod. Lectura",
                      level: "Basico",
                      rute: "/sections",
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 70),
            child: SectionBoton(indentificator: "Modo Desafio"),
          ),
        ],
      ),
    );
  }
}
