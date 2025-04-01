import 'package:flutter/material.dart';
import 'package:uapa_app/loaders/loading_animation.dart';
import 'package:uapa_app/firebase/services/auth_service.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

  /// Carga los datos del ranking desde Firebase
  Future<void> _loadRankingData() async {
    try {
      // Consulta a Firestore ordenada por score descendente
      QuerySnapshot querySnapshot =
          await FirebaseFirestore.instance
              .collection('test_results')
              .orderBy('score', descending: true)
              .get();

      // Mapea los documentos a una lista de Map
      List<Map<String, dynamic>> fetchedRanking =
          querySnapshot.docs
              .map((doc) => doc.data() as Map<String, dynamic>)
              .toList();

      if (mounted) {
        setState(() {
          rankingData = fetchedRanking;
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error loading ranking: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Obtiene el color según el nivel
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
    if (_isLoading) {
      return const Scaffold(
        body: LoadingAnimationScreen(
          title: "Cargando ranking",
          subtitle: "Obteniendo lista de estudiantes",
        ),
      );
    }
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color(0xFF082F49),
              const Color(0xFF0E3A5B).withOpacity(0.95),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildHeader(),
                      if (rankingData.isEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 40),
                          padding: const EdgeInsets.all(30),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.1),
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                Icons.emoji_events_outlined,
                                size: 60,
                                color: Colors.white.withOpacity(0.5),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                "No hay datos disponibles",
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.white.withOpacity(0.7),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (rankingData.isNotEmpty)
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildRankingItem(index),
                    childCount: rankingData.length,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE0A307), Color.fromARGB(255, 208, 178, 7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE0A307).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 15),
              const Text(
                "Top Ranking",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            "Todos los estudiantes que completaron el test",
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.9),
              fontWeight: FontWeight.w900,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRankingItem(int index) {
    final item = rankingData[index];
    final score = item['score'] ?? 0;
    final totalQuestions = item['totalQuestions'] ?? 1;
    final percentage = totalQuestions > 0 ? score / totalQuestions : 0.0;
    final Color progressColor = _getProgressColor(item['level'] ?? 'básico');

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF0E3A5B).withOpacity(0.9),
            const Color(0xFF0E3A5B).withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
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
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                _buildPosition(index),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['name'] ?? 'Usuario desconocido',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: List.generate(
                          5,
                          (i) => Icon(
                            i < (percentage * 5).round()
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            color: const Color(0xFFE0A307),
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: progressColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: progressColor.withOpacity(0.3)),
                  ),
                  child: Text(
                    item['level'] ?? 'N/A',
                    style: TextStyle(
                      color: progressColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            LinearPercentIndicator(
              lineHeight: 8,
              percent: percentage,
              backgroundColor: Colors.white.withOpacity(0.1),
              progressColor: progressColor,
              barRadius: const Radius.circular(10),
              animation: true,
              animationDuration: 1000,
              padding: EdgeInsets.zero,
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  "$score/$totalQuestions puntos",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 14,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPosition(int index) {
    final isTopThree = index < 3;
    final colors = [
      const Color(0xFFFFD700), // Gold
      const Color(0xFFC0C0C0), // Silver
      const Color(0xFFCD7F32), // Bronze
    ];

    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color:
            isTopThree
                ? colors[index].withOpacity(0.1)
                : Colors.white.withOpacity(0.1),
        border: Border.all(
          color:
              isTopThree
                  ? colors[index].withOpacity(0.5)
                  : Colors.white.withOpacity(0.2),
        ),
      ),
      child: Center(
        child: Text(
          '${index + 1}',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isTopThree ? colors[index] : Colors.white,
          ),
        ),
      ),
    );
  }
}
