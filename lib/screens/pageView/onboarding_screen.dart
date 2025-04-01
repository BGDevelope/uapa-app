import 'package:flutter/material.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int currentIndex = 0;

  final List<Map<String, String>> onboardingData = [
    {
      "title": "Bienvenido a OrtoMind",
      "description":
          "🎯 La app que revolucionará tu dominio de la ortografía con un enfoque moderno e interactivo.",
      "image": "assets/images/logo-1.png",
    },
    {
      "title": "Aprendizaje Personalizado",
      "description":
          "✨ Ejercicios adaptados a tu nivel y progreso, diseñados para maximizar tu mejora en la escritura.",
      "image": "assets/images/logo-2.png",
    },
    {
      "title": "Domina la Ortografía",
      "description":
          "🚀 Alcanza la excelencia en escritura con nuestro método innovador y efectivo.",
      "image": "assets/images/logo-3.png",
    },
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF062F44),
      body: OrientationBuilder(
        builder: (context, orientation) {
          return Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF062F44),
                      const Color(0xFF062F44).withOpacity(0.8),
                      const Color(0xFF062F44).withOpacity(0.6),
                    ],
                  ),
                ),
              ),
              SafeArea(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight:
                          orientation == Orientation.portrait
                              ? size.height
                              : size.height * 0.8,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 20),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed:
                                () => Navigator.pushReplacementNamed(
                                  context,
                                  '/',
                                ),
                            child: const Text(
                              'Saltar',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        Flexible(
                          fit: FlexFit.loose,
                          child: SizedBox(
                            height:
                                orientation == Orientation.portrait
                                    ? size.height * 0.6
                                    : size.height * 0.4,
                            child: PageView.builder(
                              controller: _pageController,
                              itemCount: onboardingData.length,
                              onPageChanged:
                                  (index) =>
                                      setState(() => currentIndex = index),
                              itemBuilder: (context, index) {
                                final data = onboardingData[index];
                                return Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal:
                                        orientation == Orientation.portrait
                                            ? 30
                                            : size.width * 0.15,
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Flexible(
                                        child: Container(
                                          height:
                                              orientation ==
                                                      Orientation.portrait
                                                  ? size.height * 0.3
                                                  : size.height * 0.25,
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(
                                                  0.2,
                                                ),
                                                blurRadius: 20,
                                                offset: const Offset(0, 10),
                                              ),
                                            ],
                                          ),
                                          child: Image.asset(
                                            data["image"]!,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        height:
                                            orientation == Orientation.portrait
                                                ? 30
                                                : 15,
                                      ),
                                      ShaderMask(
                                        shaderCallback:
                                            (bounds) => LinearGradient(
                                              colors: [
                                                Colors.white,
                                                const Color.fromARGB(
                                                  255,
                                                  218,
                                                  158,
                                                  8,
                                                ),
                                              ],
                                            ).createShader(bounds),
                                        child: Text(
                                          data["title"]!,
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize:
                                                orientation ==
                                                        Orientation.portrait
                                                    ? 28
                                                    : 22,
                                            fontWeight: FontWeight.bold,
                                            letterSpacing: 1,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                      const SizedBox(height: 15),
                                      Flexible(
                                        child: Text(
                                          data["description"]!,
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize:
                                                orientation ==
                                                        Orientation.portrait
                                                    ? 16
                                                    : 14,
                                            height: 1.5,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            onboardingData.length,
                            (index) => Container(
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(3),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.yellow.shade700.withOpacity(
                                      0.3,
                                    ),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                width: currentIndex == index ? 24 : 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(3),
                                  color:
                                      currentIndex == index
                                          ? Colors.yellow.shade700
                                          : Colors.white.withOpacity(0.5),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal:
                                orientation == Orientation.portrait
                                    ? 30
                                    : size.width * 0.2,
                            vertical: 10,
                          ),
                          child: ElevatedButton(
                            onPressed: () {
                              if (currentIndex < onboardingData.length - 1) {
                                _pageController.nextPage(
                                  duration: const Duration(milliseconds: 500),
                                  curve: Curves.easeInOut,
                                );
                              } else {
                                Navigator.pushReplacementNamed(context, '/');
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color.fromARGB(
                                255,
                                196,
                                142,
                                5,
                              ),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 8,
                              shadowColor: const Color.fromARGB(
                                255,
                                211,
                                154,
                                9,
                              ).withOpacity(0.5),
                            ),
                            child: Text(
                              currentIndex == onboardingData.length - 1
                                  ? 'Comenzar Ahora'
                                  : 'Continuar',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
