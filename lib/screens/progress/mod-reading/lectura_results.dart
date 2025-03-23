import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uapa_app/screens/progress/lectura_exercise_screen.dart';

class ResultadoLecturaScreen extends StatelessWidget {
  final int level;
  final double score;
  final List<Map<String, dynamic>> incorrectAnswers;

  const ResultadoLecturaScreen({
    Key? key,
    required this.level,
    required this.score,
    required this.incorrectAnswers,
  }) : super(key: key);

  int _calculateStars() {
    if (score >= 95) return 3;
    if (score >= 80) return 2;
    if (score >= 70) return 1;
    return 0;
  }

  Future<void> _saveProgress() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    int stars = _calculateStars();
    bool passed = stars > 0;

    DocumentReference userRef = FirebaseFirestore.instance
        .collection('test_results')
        .doc(user.uid);

    await userRef.set({
      'reading_progress': {
        'level_$level': {
          'completed': passed,
          'stars': stars,
          'score': score,
          'timestamp': FieldValue.serverTimestamp(),
        },
        // If passed, unlock next level
        if (passed && level < 100)
          'level_${level + 1}': {
            'unlocked': true,
            'timestamp': FieldValue.serverTimestamp(),
          },
      },
    }, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    int stars = _calculateStars();
    bool passed = stars > 0;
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
                      passed ? "¡Felicidades! 🎉" : "¡Inténtalo de nuevo! 💪",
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
                      passed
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
                            color:
                                passed
                                    ? const Color(0xFF2ECC71).withOpacity(0.1)
                                    : Colors.redAccent.withOpacity(0.1),
                            border: Border.all(
                              color:
                                  passed
                                      ? const Color(0xFF2ECC71).withOpacity(0.3)
                                      : Colors.redAccent.withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                        ),
                        Text(
                          "${score.toStringAsFixed(0)}%",
                          style: TextStyle(
                            fontSize: screenSize.width * 0.08,
                            fontWeight: FontWeight.bold,
                            color:
                                passed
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(3, (index) {
                        return Container(
                          margin: EdgeInsets.symmetric(
                            horizontal: screenSize.width * 0.02,
                          ),
                          child: Icon(
                            Icons.star_rounded,
                            size: screenSize.width * 0.12,
                            color:
                                index < stars
                                    ? const Color(0xFFE0A307)
                                    : Colors.white.withOpacity(0.2),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),

              if (passed && incorrectAnswers.isNotEmpty)
                Expanded(
                  child: Container(
                    margin: EdgeInsets.symmetric(
                      horizontal: screenSize.width * 0.04,
                    ),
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
                            padding: EdgeInsets.symmetric(
                              vertical: screenSize.height * 0.01,
                            ),
                            itemBuilder: (context, index) {
                              final question = incorrectAnswers[index];
                              return Container(
                                margin: EdgeInsets.only(
                                  bottom: screenSize.height * 0.015,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.08),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.1),
                                    width: 1,
                                  ),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(
                                    screenSize.width * 0.04,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        question["question"],
                                        style: TextStyle(
                                          fontSize: screenSize.width * 0.04,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      SizedBox(
                                        height: screenSize.height * 0.01,
                                      ),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.close,
                                            color: Colors.redAccent,
                                            size: screenSize.width * 0.04,
                                          ),
                                          SizedBox(
                                            width: screenSize.width * 0.02,
                                          ),
                                          Expanded(
                                            child: Text(
                                              "Tu respuesta: ${question["selectedAnswer"] == 'null' ? 'Sin respuesta (Tiempo agotado)' : question["selectedAnswer"]}",
                                              style: TextStyle(
                                                color: Colors.redAccent,
                                                fontSize:
                                                    screenSize.width * 0.035,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(
                                        height: screenSize.height * 0.005,
                                      ),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.check_circle,
                                            color: const Color(0xFF2ECC71),
                                            size: screenSize.width * 0.04,
                                          ),
                                          SizedBox(
                                            width: screenSize.width * 0.02,
                                          ),
                                          Expanded(
                                            child: Text(
                                              "Correcta: ${question["correctAnswer"]}",
                                              style: TextStyle(
                                                color: const Color(0xFF2ECC71),
                                                fontSize:
                                                    screenSize.width * 0.035,
                                              ),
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
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      height: screenSize.height * 0.06,
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: (passed
                                    ? const Color(0xFFE0A307)
                                    : Colors.redAccent)
                                .withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () async {
                          await _saveProgress();
                          if (passed) {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => const LecturaExerciseScreen(
                                      initialProgress: 0.0,
                                    ),
                              ),
                              (route) => false,
                            );
                          } else {
                            Navigator.pop(context, "retry");
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              passed
                                  ? const Color(0xFFE0A307)
                                  : Colors.redAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              passed ? "Volver a los niveles" : "Reintentar",
                              style: TextStyle(
                                fontSize: screenSize.width * 0.045,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (!passed) ...[
                      SizedBox(height: screenSize.height * 0.02),
                      Container(
                        width: double.infinity,
                        height: screenSize.height * 0.06,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => const LecturaExerciseScreen(
                                      initialProgress: 0.0,
                                    ),
                              ),
                              (route) => false,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white.withOpacity(0.1),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "Ver todos los niveles",
                                style: TextStyle(
                                  fontSize: screenSize.width * 0.045,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
