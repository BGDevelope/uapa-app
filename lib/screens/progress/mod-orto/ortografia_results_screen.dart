import 'package:flutter/material.dart';
import 'package:uapa_app/screens/progress/orto_exercise_screen.dart';

class OrtografiaResultsScreen extends StatelessWidget {
  final int level;
  final double finalScore;
  final List<Map<String, dynamic>> incorrectAnswers;

  const OrtografiaResultsScreen({
    super.key,
    required this.level,
    required this.finalScore,
    required this.incorrectAnswers,
  });

  /// 🔹 Método para obtener las estrellas según la puntuación
  Widget _getStars() {
    int stars;
    if (finalScore >= 95) {
      stars = 3; // ⭐⭐⭐
    } else if (finalScore >= 80) {
      stars = 2; // ⭐⭐
    } else if (finalScore >= 70) {
      stars = 1; // ⭐
    } else {
      stars = 0; // ❌ No pasa
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        3, // Siempre se muestran tres estrellas
        (index) => Icon(
          Icons.star,
          color:
              index < stars
                  ? Colors.amber
                  : const Color.fromARGB(
                    78,
                    194,
                    187,
                    187,
                  ), // Las estrellas vacías son grises
          size: 40,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool hasPassed = finalScore >= 70;
    final Size screenSize = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF022B3A),
              const Color(0xFF063B54).withOpacity(0.95),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(screenSize.width * 0.05),
                child: Column(
                  children: [
                    Text(
                      hasPassed
                          ? "¡Felicidades! 🎉"
                          : "¡Inténtalo de nuevo! 💪",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: screenSize.width * 0.07,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: screenSize.height * 0.01),
                    Text(
                      hasPassed
                          ? "Has completado el nivel exitosamente"
                          : "¡No te rindas, sigue intentando!",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: screenSize.width * 0.04,
                        color: Colors.white.withOpacity(0.7),
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                margin: EdgeInsets.all(screenSize.width * 0.04),
                padding: EdgeInsets.all(screenSize.width * 0.06),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.1),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: screenSize.width * 0.3,
                          height: screenSize.width * 0.3,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: hasPassed
                                ? const Color(0xFF2ECC71).withOpacity(0.1)
                                : Colors.redAccent.withOpacity(0.1),
                            border: Border.all(
                              color: hasPassed
                                  ? const Color(0xFF2ECC71).withOpacity(0.3)
                                  : Colors.redAccent.withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                        ),
                        Text(
                          "${finalScore.toStringAsFixed(0)}%",
                          style: TextStyle(
                            fontSize: screenSize.width * 0.08,
                            fontWeight: FontWeight.bold,
                            color: hasPassed
                                ? const Color(0xFF2ECC71)
                                : Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenSize.height * 0.02),
                    Text(
                      "Nivel $level",
                      style: TextStyle(
                        fontSize: screenSize.width * 0.05,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: screenSize.height * 0.02),
                    _getStars(),
                  ],
                ),
              ),

              if (hasPassed && incorrectAnswers.isNotEmpty)
                Expanded(
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: screenSize.width * 0.04),
                    child: Column(
                      children: [
                        Text(
                          "Repasa tus errores",
                          style: TextStyle(
                            fontSize: screenSize.width * 0.045,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withOpacity(0.9),
                            letterSpacing: 0.5,
                          ),
                        ),
                        SizedBox(height: screenSize.height * 0.02),
                        Expanded(
                          child: ListView.builder(
                            itemCount: incorrectAnswers.length,
                            padding: EdgeInsets.symmetric(vertical: screenSize.height * 0.01),
                            itemBuilder: (context, index) {
                              final question = incorrectAnswers[index];
                              return Container(
                                margin: EdgeInsets.only(bottom: screenSize.height * 0.015),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.1),
                                    width: 1,
                                  ),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(screenSize.width * 0.04),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        question["question"],
                                        style: TextStyle(
                                          fontSize: screenSize.width * 0.04,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      SizedBox(height: screenSize.height * 0.01),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.close,
                                            color: Colors.redAccent,
                                            size: screenSize.width * 0.04,
                                          ),
                                          SizedBox(width: screenSize.width * 0.02),
                                          Text(
                                            question["userAnswer"],
                                            style: TextStyle(
                                              color: Colors.redAccent,
                                              fontSize: screenSize.width * 0.035,
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: screenSize.height * 0.005),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.check_circle,
                                            color: const Color(0xFF2ECC71),
                                            size: screenSize.width * 0.04,
                                          ),
                                          SizedBox(width: screenSize.width * 0.02),
                                          Text(
                                            question["correctAnswer"],
                                            style: TextStyle(
                                              color: const Color(0xFF2ECC71),
                                              fontSize: screenSize.width * 0.035,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              Padding(
                padding: EdgeInsets.all(screenSize.width * 0.05),
                child: Container(
                  width: double.infinity,
                  height: screenSize.height * 0.06,
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: (hasPassed ? const Color(0xFFE0A307) : Colors.redAccent).withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      final currentContext = context;
                      Navigator.popAndPushNamed(
                        currentContext,
                        '/home',
                        arguments: {
                          'initialProgress': hasPassed ? level / 100.0 : (level - 1) / 100.0,
                        },
                      );
                      Future.delayed(const Duration(milliseconds: 300), () {
                        if (currentContext.mounted) {
                          Navigator.push(
                            currentContext,
                            MaterialPageRoute(
                              builder: (_) => OrtografiaExerciseScreen(
                                initialProgress: hasPassed ? level / 100.0 : (level - 1) / 100.0,
                              ),
                            ),
                          );
                        }
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: hasPassed ? const Color(0xFFE0A307) : Colors.redAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: Text(
                      hasPassed ? "Continuar" : "Reintentar",
                      style: TextStyle(
                        fontSize: screenSize.width * 0.045,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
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
