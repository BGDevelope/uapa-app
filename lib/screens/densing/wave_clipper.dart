import 'package:flutter/material.dart';

/// CustomClipper que dibuja una ola (wave) en la parte inferior.
class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    // Iniciamos en la esquina superior izquierda
    final path = Path()..lineTo(0, size.height - 50);

    // Curva hacia la esquina superior derecha
    path.quadraticBezierTo(
      size.width * 0.5, // Punto de control en el medio del ancho
      size.height, // Llevamos la curva un poco más abajo
      size.width, // Final de la curva en la esquina superior derecha
      size.height - 50, // con un offset de 50 hacia arriba
    );

    // Cerramos el camino hacia la parte superior derecha
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return false;
  }
}
