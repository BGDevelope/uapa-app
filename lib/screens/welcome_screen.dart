import 'package:flutter/material.dart';
import 'package:uapa_app/screens/interactice_button.dart'; // Importa tu widget personalizado
import 'login_screen.dart';
import 'register_screen.dart';

/// Función para crear una transición personalizada con animación de deslizamiento.
Route createRoute(Widget page) {
  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(1.0, 0.0);
      const end = Offset.zero;
      const curve = Curves.ease;
      final tween = Tween(
        begin: begin,
        end: end,
      ).chain(CurveTween(curve: curve));
      return SlideTransition(position: animation.drive(tween), child: child);
    },
  );
}

/// Pantalla de bienvenida con diseño elegante y animaciones
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        color: const Color.fromARGB(255, 6, 59, 84), // Fondo azul oscuro
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Óvalo amarillo de fondo
            Positioned(
              top: -size.height * 0.3,
              child: Container(
                width: size.width * 1.5,
                height: size.height * 0.6,
                decoration: BoxDecoration(
                  color: Colors.yellow[700],
                  borderRadius: BorderRadius.circular(size.height * 0.3),
                ),
              ),
            ),
            // Texto "OrtoMind" en la parte superior
            Positioned(
              top: size.height * 0.1,
              child: Text(
                'OrtoMind',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      offset: Offset(2, 2),
                      blurRadius: 3,
                      color: Colors.black38,
                    ),
                  ],
                ),
              ),
            ),
            // Columna centrada con los botones
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InteractiveButton(
                  label: 'Iniciar Sesión',
                  onPressed: () {
                    // Con animación personalizada:
                    Navigator.push(context, createRoute(LoginScreen()));

                    // O con rutas nombradas, sin animación personalizada:
                    // Navigator.pushNamed(context, '/login');
                  },
                ),
                const SizedBox(height: 20),
                InteractiveButton(
                  label: 'Registrarse',
                  onPressed: () {
                    Navigator.push(context, createRoute(RegisterScreen()));
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
