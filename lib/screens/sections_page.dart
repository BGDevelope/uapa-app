import 'package:flutter/material.dart';
import 'package:uapa_app/screens/widget/section_boton_widget.dart';

class Sections extends StatelessWidget {
  const Sections({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 6, 59, 84),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SectionBoton(indentificator: "Seccion 1"),

            SectionBoton(indentificator: "Seccion 2"),

            SectionBoton(indentificator: "Seccion 3"),

            SectionBoton(indentificator: "Seccion 4"),

            SectionBoton(indentificator: "Seccion 5"),

            SectionBoton(indentificator: "Seccion 5"),
          ],
        ),
      ),
    );
  }
}
