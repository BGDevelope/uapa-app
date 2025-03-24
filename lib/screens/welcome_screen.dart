import 'login_screen.dart';
import 'register_screen.dart';
import 'package:flutter/material.dart';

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

// Pantalla de bienvenida con diseño elegante y animaciones
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF062F44),
              const Color(0xFF062F44),
              const Color(0xFF062F44),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Decorative wave shape
            Positioned(
              top: -size.height * 0.2,
              left: -size.width * 0.1,
              right: -size.width * 0.1,
              child: Container(
                height: size.height * 0.5,
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 209, 153, 11),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(size.width * 0.5),
                    bottomRight: Radius.circular(size.width * 0.5),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
              ),
            ),
            // Content
            SafeArea(
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  // Logo and Title
                  Column(
                    children: [
                      Container(
                        width: size.width * 0.3,
                        height: size.width * 0.3,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.school,
                          size: size.width * 0.15,
                          color: const Color.fromARGB(255, 209, 153, 11),
                        ),
                      ),
                      const SizedBox(height: 20),
                      ShaderMask(
                        shaderCallback:
                            (bounds) => LinearGradient(
                              colors: [Colors.white, Colors.yellow.shade700],
                            ).createShader(bounds),
                        child: const Text(
                          'OrtoMind',
                          style: TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Aprende y mejora tu ortografía',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.8),
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(flex: 2),
                  // Buttons
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      children: [
                        _buildButton(
                          context,
                          'Iniciar Sesión',
                          Color.fromARGB(255, 209, 153, 11),
                          Colors.white,
                          () => Navigator.push(
                            context,
                            createRoute(const LoginScreen()),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildButton(
                          context,
                          'Registrarse',
                          Colors.transparent,
                          Colors.yellow[700]!,
                          () => Navigator.push(
                            context,
                            createRoute(const RegisterScreen()),
                          ),
                          isBordered: true,
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(
    BuildContext context,
    String text,
    Color bgColor,
    Color textColor,
    VoidCallback onPressed, {
    bool isBordered = false,
  }) {
    return Container(
      width: double.infinity,
      height: 55,
      decoration: BoxDecoration(
        boxShadow:
            isBordered
                ? null
                : [
                  BoxShadow(
                    color: bgColor.withOpacity(0.5),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: textColor,
          elevation: isBordered ? 0 : 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side:
                isBordered
                    ? BorderSide(color: Colors.yellow[700]!, width: 2)
                    : BorderSide.none,
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }
}
