import 'package:flutter/material.dart';

/// Pantalla de onboarding para OrtoMind.
/// Muestra tres páginas de información antes de entrar a la app.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int currentIndex = 0;

  // Lista de páginas de información. Puedes agregar o modificar el contenido.
  final List<Map<String, String>> onboardingData = [
    {
      "title": "Bienvenido a OrtoMind",
      "description":
          "🎉 Bienvenido a OrtoMind, la app que te ayudará a dominar la ortografía de manera divertida e interactiva. 🎉",
      "image": "assets/images/logo-1.png",
    },
    {
      "title": "Aprende con Ejercicios Personalizados",
      "description":
          "Mejora tu escritura con actividades diseñadas para corregir errores ortográficos comunes y reforzar las reglas de escritura.",
      "image": "assets/images/logo-2.png",
    },
    {
      "title": "Aprende, Mejora y Domina la Ortografía con OrtoMind",
      "description":
          "🎯 Con OrtoMind, aprender ortografía nunca ha sido tan fácil y entretenido. ¡Empieza ahora y conviértete en un experto en la escritura! 🚀",
      "image": "assets/images/logo-3.png",
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Función para avanzar en el onboarding o finalizarlo
  void _onNext() {
    if (currentIndex < onboardingData.length - 1) {
      _pageController.animateToPage(
        currentIndex + 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
    } else {
      // Al finalizar el onboarding, navega a la pantalla de bienvenida (o login)
      Navigator.pushReplacementNamed(context, '/');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color.fromARGB(
        255,
        6,
        59,
        84,
      ), // Fondo azul oscuro
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: onboardingData.length,
                onPageChanged: (index) {
                  setState(() {
                    currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  final data = onboardingData[index];
                  return Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Imagen representativa (usa Image.asset si tienes las imágenes)
                        SizedBox(
                          height: size.height * 0.3,
                          child:
                              data["image"] != null
                                  ? Image.asset(
                                    data["image"]!,
                                    fit: BoxFit.contain,
                                  )
                                  : const Placeholder(),
                        ),
                        const SizedBox(height: 32),
                        // Título de la página
                        Text(
                          data["title"]!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        // Descripción o contenido informativo
                        Text(
                          data["description"]!,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            // Indicador de páginas (puntos)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                onboardingData.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: currentIndex == index ? 12 : 8,
                  height: currentIndex == index ? 12 : 8,
                  decoration: BoxDecoration(
                    color:
                        currentIndex == index
                            ? Colors.yellow[700]
                            : const Color.fromARGB(183, 255, 255, 255),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Botón para avanzar (o finalizar) el onboarding
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: ElevatedButton(
                onPressed: _onNext,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  backgroundColor: Colors.yellow[700],
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  currentIndex == onboardingData.length - 1
                      ? 'Comenzar'
                      : 'Siguiente',
                  style: const TextStyle(fontSize: 18),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
