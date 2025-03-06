import 'dart:async';
import 'package:lottie/lottie.dart';
import 'package:flutter/material.dart';

class LoadingAnimationScreen extends StatefulWidget {
  const LoadingAnimationScreen({super.key});

  @override
  _LoadingAnimationScreenState createState() => _LoadingAnimationScreenState();
}

class _LoadingAnimationScreenState extends State<LoadingAnimationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late Animation<double> _scaleAnimation;
  int _currentImageIndex = 0; // 🔄 Índice de la animación actual

  final List<String> _animations = [
    'assets/animations/loaders.json',
    'assets/animations/typing.json',
    'assets/animations/typing-2.json',
    'assets/animations/typing-3.json',
    'assets/animations/typing-4.json',
    'assets/animations/person.json',
  ];

  @override
  void initState() {
    super.initState();

    // 🔹 Controlador de animación
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    // 🔹 Animación de opacidad (Fade In - Fade Out)
    _opacityAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // 🔹 Animación de escalado (Pulsación)
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // 🔄 Alternar imágenes cada 2 segundos
    Timer.periodic(const Duration(seconds: 6), (timer) {
      if (mounted) {
        setState(() {
          _currentImageIndex = (_currentImageIndex + 1) % _animations.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF063B54), // Fondo elegante
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🔄 Switcher para cambiar entre tres imágenes
            AnimatedSwitcher(
              duration: const Duration(seconds: 1),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Lottie.asset(
                  _animations[_currentImageIndex], // 🔄 Animación actual
                  key: ValueKey(
                    _currentImageIndex,
                  ), // Clave única para animación
                  width: 200,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 🔥 Animación de opacidad para el texto
            FadeTransition(
              opacity: _opacityAnimation,
              child: const Text(
                "Preparando preguntas...",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
