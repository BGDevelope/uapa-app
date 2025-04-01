import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uapa_app/loaders/loading_animation.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';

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

  Future<void> _loadRankingData() async {
    try {
      QuerySnapshot querySnapshot =
          await FirebaseFirestore.instance
              .collection('test_results')
              .orderBy('score', descending: true)
              .get();

      List<Map<String, dynamic>> filteredRanking =
          querySnapshot.docs
              .map((doc) => doc.data() as Map<String, dynamic>)
              .where((item) {
                final level = item['level']?.toString().toLowerCase() ?? '';
                return level == 'avanzado' || level == 'intermedio';
              })
              .toList();

      if (mounted) {
        setState(() {
          rankingData = filteredRanking;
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

  Color _getProgressColor(String level) {
    switch (level.toLowerCase()) {
      case 'basico':
        return const Color.fromARGB(255, 155, 7, 7);
      case 'intermedio':
        return const Color(0xFF19B5D1);
      case 'avanzado':
        return const Color.fromARGB(255, 248, 170, 52);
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
                      if (rankingData.isEmpty) _buildEmptyState(),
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
              SliverPadding(padding: const EdgeInsets.only(bottom: 20)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      margin: const EdgeInsets.only(top: 40),
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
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
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE0A307), Color(0xFF5E4802)],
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
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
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
                  shadows: [
                    Shadow(
                      offset: Offset(0, 2),
                      blurRadius: 4,
                      color: Color.fromARGB(130, 0, 0, 0),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            "Usuarios Destacados",
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.9),
              fontWeight: FontWeight.w900,
              letterSpacing: 0.3,
              shadows: const [
                Shadow(
                  offset: Offset(0, 1),
                  blurRadius: 2,
                  color: Color.fromARGB(100, 0, 0, 0),
                ),
              ],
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
    final isTopThree = index < 3;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors:
              isTopThree
                  ? [
                    const Color(0xFF1A4971).withOpacity(0.95),
                    const Color(0xFF1A4971).withOpacity(0.85),
                  ]
                  : [
                    const Color(0xFF0E3A5B).withOpacity(0.9),
                    const Color(0xFF0E3A5B).withOpacity(0.7),
                  ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color:
              isTopThree
                  ? Colors.white.withOpacity(0.2)
                  : Colors.white.withOpacity(0.1),
        ),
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
                        style: TextStyle(
                          fontSize: isTopThree ? 20 : 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 0.5,
                          shadows:
                              isTopThree
                                  ? const [
                                    Shadow(
                                      offset: Offset(0, 1),
                                      blurRadius: 2,
                                      color: Color.fromARGB(100, 0, 0, 0),
                                    ),
                                  ]
                                  : null,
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
                            color:
                                isTopThree
                                    ? const Color.fromARGB(255, 233, 200, 14)
                                    : const Color(0xFFE0A307),
                            size: isTopThree ? 24 : 20,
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
                    color: progressColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: progressColor.withOpacity(0.4),
                      width: isTopThree ? 2 : 1,
                    ),
                    boxShadow:
                        isTopThree
                            ? [
                              BoxShadow(
                                color: progressColor.withOpacity(0.2),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ]
                            : null,
                  ),
                  child: Text(
                    item['level'] ?? 'N/A',
                    style: TextStyle(
                      color: progressColor,
                      fontWeight: FontWeight.w600,
                      fontSize: isTopThree ? 16 : 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            LinearPercentIndicator(
              lineHeight: isTopThree ? 10 : 8,
              percent: percentage,
              backgroundColor: Colors.white.withOpacity(0.1),
              progressColor: progressColor,
              barRadius: const Radius.circular(10),
              animation: true,
              animationDuration: 1000,
              padding: EdgeInsets.zero,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: progressColor.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        color: progressColor,
                        size: isTopThree ? 22 : 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "Puntuación",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: isTopThree ? 15 : 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        "$score/$totalQuestions",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isTopThree ? 16 : 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "(${(percentage * 100).toInt()}%)",
                        style: TextStyle(
                          color: progressColor,
                          fontSize: isTopThree ? 15 : 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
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
