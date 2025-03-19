import 'package:flutter/material.dart';
import 'package:uapa_app/firebase/services/auth_service.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:flutter_custom_clippers/flutter_custom_clippers.dart';

class RankingScreen extends StatefulWidget {
  const RankingScreen({Key? key}) : super(key: key);

  @override
  _RankingScreenState createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen> {
  List<Map<String, dynamic>> rankingData = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRankingData();
  }

  /// 🔹 Carga los datos del ranking desde Firebase
  /// 🔹 Carga los datos del ranking desde Firebase
  Future<void> _loadRankingData() async {
    final authService = AuthService();
    List<Map<String, dynamic>> fetchedRanking = await authService.getRanking();

    // 🔹 Filtrar los datos eliminando los que tienen nivel "básico"
    List<Map<String, dynamic>> filteredRanking =
        fetchedRanking
            .where((item) => item['level']?.toLowerCase() != 'básico')
            .toList();

    if (mounted) {
      setState(() {
        rankingData = filteredRanking;
        _isLoading = false;
      });
    }
  }

  /// 🔹 Obtiene el color según el nivel
  Color _getProgressColor(String level) {
    switch (level.toLowerCase()) {
      case 'básico':
        return Colors.redAccent;
      case 'intermedio':
        return const Color.fromARGB(255, 25, 181, 209);
      case 'avanzado':
        return Colors.amber;
      default:
        return Colors.greenAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF063B54),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child:
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : rankingData.isEmpty
                  ? const Center(
                    child: Text(
                      "No hay datos de ranking disponibles.",
                      style: TextStyle(fontSize: 18, color: Colors.white70),
                    ),
                  )
                  : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 20),
                      _buildRankingList(),
                    ],
                  ),
        ),
      ),
    );
  }

  /// 🔹 Encabezado del ranking
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF015A80), Color(0xFFF3D737)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.emoji_events_rounded,
            color: Colors.yellow,
            size: 28,
          ),
          const SizedBox(width: 8),
          const Text(
            "Top 10 Evolución del Test",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 Lista de jugadores en el ranking
  Widget _buildRankingList() {
    return Expanded(
      child: ListView.builder(
        itemCount: rankingData.length,
        itemBuilder: (context, index) {
          final item = rankingData[index];
          final int score = item['score'];
          final int totalQuestions = item['totalQuestions'];
          final double percentage = score / totalQuestions;
          final Color progressColor = _getProgressColor(item['level']);

          return Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ClipPath(
              clipper: WaveClipperTwo(flip: true, reverse: false),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      progressColor.withOpacity(0.8),
                      progressColor.withOpacity(0.4),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildRankingPosition(index),
                        const SizedBox(width: 12),
                        _buildUserInfo(item, percentage),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildProgressBar(percentage, progressColor),
                    const SizedBox(height: 8),
                    Text(
                      "Puntuación: $score / $totalQuestions - Nivel: ${item['level']}",
                      style: const TextStyle(
                        fontSize: 15,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// 🔹 Construye la posición en el ranking
  Widget _buildRankingPosition(int index) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.2),
      ),
      alignment: Alignment.center,
      child: Text(
        '${index + 1}',
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  /// 🔹 Construye la información del usuario con estrellas dinámicas
  Widget _buildUserInfo(Map<String, dynamic> item, double percentage) {
    int score = item['score'];
    int totalQuestions = item['totalQuestions'];

    int starCount = 0;

    if (totalQuestions == 20) {
      if (score == 20) {
        starCount = 5; // 20 respuestas correctas = 5 estrellas
      } else if (score == 19) {
        starCount = 4; // 19 respuestas correctas = 4 estrellas
      } else if (score == 18) {
        starCount = 3; // 18 respuestas correctas = 3 estrellas
      } else if (score >= 16 || score <= 17) {
        starCount = 2; // 18 respuestas correctas = 3 estrellas
      } else {
        starCount = (score * 5 ~/ 20); // Para cualquier otro caso
      }
    }

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item['name'] ?? 'Usuario',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: List.generate(
              5,
              (index) => Icon(
                index < starCount ? Icons.star : Icons.star_border,
                color: Colors.yellow,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 Construye la barra de progreso
  Widget _buildProgressBar(double percentage, Color progressColor) {
    return LinearPercentIndicator(
      lineHeight: 10.0,
      percent: percentage,
      progressColor: progressColor,
      backgroundColor: Colors.white24,
      barRadius: const Radius.circular(16),
      animation: true,
      animationDuration: 800,
    );
  }
}
