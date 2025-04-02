import 'package:flutter/material.dart';
import 'package:uapa_app/screens/home_screen.dart';

class ResultScreen extends StatelessWidget {
  final int correctAnswers;
  final int totalPreguntas;
  final List<String> selectedAnswers;
  final List<dynamic> data;

  const ResultScreen({
    required this.correctAnswers,
    required this.totalPreguntas,
    required this.selectedAnswers,
    required this.data,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double score = (correctAnswers / totalPreguntas) * 100;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF082F49), Color(0xFF0E3A5B)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(score),
              const SizedBox(height: 20),
              _buildScoreCard(score),
              const SizedBox(height: 20),
              _buildResultsList(),
              _buildActionButtons(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(double score) {
    return Container(
      padding: const EdgeInsets.all(25),
      child: Column(
        children: [
          const Text(
            "Resultados del Desafío",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: 0.5,
              fontFamily: 'LobsterTwo-BoldItalic',
            ),
          ),
          Text(
            "${score.toStringAsFixed(0)}% Completado",
            style: TextStyle(
              fontSize: 20,
              color: Colors.white.withOpacity(0.9),
              letterSpacing: 0.5,
              fontFamily: 'LobsterTwo-BoldItalic',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreCard(double score) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildScoreItem(
            icon: Icons.check_circle_outline,
            value: correctAnswers,
            label: "Correctas",
            color: const Color(0xFF4CAF50),
          ),
          _buildScoreItem(
            icon: Icons.cancel_outlined,
            value: totalPreguntas - correctAnswers,
            label: "Incorrectas",
            color: const Color(0xFFFF5252),
          ),
          _buildScoreItem(
            icon: Icons.star_rounded,
            value: totalPreguntas,
            label: "Total",
            color: const Color(0xFFE0A307),
          ),
        ],
      ),
    );
  }

  Widget _buildScoreItem({
    required IconData icon,
    required int value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(icon, color: color, size: 30),
        ),
        const SizedBox(height: 8),
        Text(
          value.toString(),
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.7)),
        ),
      ],
    );
  }

  Widget _buildResultsList() {
    return Expanded(
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: data.length,
        itemBuilder: (context, index) {
          bool isCorrect =
              selectedAnswers[index] == data[index]['correctAnswer'];
          return Container(
            margin: const EdgeInsets.only(bottom: 15),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color:
                    isCorrect
                        ? const Color(0xFF4CAF50).withOpacity(0.3)
                        : const Color(0xFFFF5252).withOpacity(0.3),
              ),
            ),
            child: ExpansionTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color:
                      isCorrect
                          ? const Color(0xFF4CAF50).withOpacity(0.1)
                          : const Color(0xFFFF5252).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isCorrect ? Icons.check_circle : Icons.cancel,
                  color:
                      isCorrect
                          ? const Color(0xFF4CAF50)
                          : const Color(0xFFFF5252),
                ),
              ),
              title: Text(
                "Pregunta ${index + 1}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data[index]['descripcion'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildAnswerRow(
                        "Tu respuesta:",
                        selectedAnswers[index],
                        isCorrect,
                      ),
                      const SizedBox(height: 8),
                      _buildAnswerRow(
                        "Correcta:",
                        data[index]['correctAnswer'],
                        true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAnswerRow(String label, String answer, bool isCorrect) {
    return Wrap(
      // Changed from Row to Wrap
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14),
        ),
        const SizedBox(width: 8),
        Flexible(
          // Added Flexible
          child: Text(
            answer,
            style: TextStyle(
              color:
                  isCorrect ? const Color(0xFF4CAF50) : const Color(0xFFFF5252),
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            overflow: TextOverflow.ellipsis, // Added overflow handling
            maxLines: 2, // Allow up to 2 lines
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed:
                  () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                    (route) => false,
                  ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE0A307),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 4,
              ),
              child: const Text(
                "FINALIZAR",
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
