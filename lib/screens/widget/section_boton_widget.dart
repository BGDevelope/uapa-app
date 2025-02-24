import 'package:flutter/material.dart';

class SectionBoton extends StatelessWidget {
  final String indentificator;

  const SectionBoton({super.key, required this.indentificator});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        height: 75,
        width: 320,
        decoration: BoxDecoration(
          border: Border.all(color: Color.fromRGBO(3, 169, 240, 1)),
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        child: Center(
          child: Container(
            height: 50,
            width: 300,
            decoration: BoxDecoration(
              color: Color.fromARGB(255, 251, 192, 45),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                indentificator,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 25,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
