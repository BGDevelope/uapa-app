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

  /// 🔹 Carga el ranking desde Firebase
  Future<void> _loadRankingData() async {
    final authService = AuthService();
    List<Map<String, dynamic>> fetchedRanking = await authService.getRanking();

    // Verifica si el widget todavía esta en el árbol
    if (mounted) {
      setState(() {
        // Filtramos para mostrar solo niveles "intermedio" y "avanzado"
        rankingData =
            fetchedRanking.where((item) {
              String level = item['level'].toString().toLowerCase();
              return level == 'intermedio' || level == 'avanzado';
            }).toList();

        _isLoading = false;
      });
    }
  }

  /// 🔹 Color del indicador según el nivel

  Color _getProgressColor(String level) {
    switch (level.toLowerCase()) {
      case 'básico':
        return Colors.redAccent;
      case 'intermedio':
        return Colors.cyanAccent;
      case 'avanzado':
        return Colors.amberAccent;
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

  /// 🔹 Lista del ranking
  Widget _buildRankingList() {
    return Expanded(
      child: ListView.builder(
        itemCount: rankingData.length,
        itemBuilder: (context, index) {
          final item = rankingData[index];
          final double percentage = item['score'] / item['totalQuestions'];
          final Color progressColor = _getProgressColor(item['level']);

          return Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ClipPath(
              clipper: WaveClipperTwo(flip: true, reverse: false),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF00ACC1), Color(0xFF006064)],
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
                      "Puntuación: ${item['score']} / ${item['totalQuestions']} - Nivel: ${item['level']}",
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

  /// 🔹 Construye la información del usuario
  Widget _buildUserInfo(Map<String, dynamic> item, double percentage) {
    int starCount = ((percentage) * 5).round();
    if (starCount > 5) starCount = 5;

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
              (starIndex) => Icon(
                starIndex < starCount ? Icons.star : Icons.star_border,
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
