import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import 'package:flutter_custom_clippers/flutter_custom_clippers.dart';
import 'package:uapa_app/screens/archive/database.dart'; // Importa la lógica de la base de datos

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
    // Cargar los usuarios almacenados
    await loadDatabase();
    // Filtrar a los usuarios que tengan información de test (clave 'score')
    List<Map<String, dynamic>> usersWithTest =
        fakeDatabase.where((user) => user.containsKey('score')).toList();

    // Ordenar primero por score descendente y, en caso de empate,
    // ordenar por timestamp descendente (el test más reciente primero)
    usersWithTest.sort((a, b) {
      int scoreComparison = b['score'].compareTo(a['score']);
      if (scoreComparison == 0) {
        return b['timestamp'].compareTo(a['timestamp']);
      }
      return scoreComparison;
    });

    // Tomar los 10 mejores
    setState(() {
      rankingData = usersWithTest.take(10).toList();
      _isLoading = false;
    });
  }

  // Color del indicador según el nivel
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
                      // CONTENEDOR LLAMATIVO PARA EL TÍTULO
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color.fromARGB(255, 1, 90, 128),
                              Color.fromARGB(255, 243, 215, 55),
                            ],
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
                            Text(
                              "Top 10 Evolución del Test",
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    offset: const Offset(0, 2),
                                    blurRadius: 3,
                                    color: Colors.black26,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Lista del ranking
                      Expanded(
                        child: ListView.builder(
                          itemCount: rankingData.length,
                          itemBuilder: (context, index) {
                            final item = rankingData[index];
                            final int score = item['score'];
                            final int totalQuestions = item['totalQuestions'];
                            final double percentage = score / totalQuestions;
                            final Color progressColor = _getProgressColor(
                              item['level'],
                            );
                            // Cálculo de estrellas (rating parcial)
                            int starCount =
                                ((score / totalQuestions) * 5).round();
                            if (starCount > 5) starCount = 5;

                            // Envolver cada ítem en TweenAnimationBuilder para la animación
                            return TweenAnimationBuilder<double>(
                              tween: Tween<double>(begin: 0, end: 1),
                              duration: const Duration(milliseconds: 600),
                              curve: Curves.easeOut,
                              builder: (context, value, child) {
                                return Opacity(
                                  opacity: value,
                                  child: Transform.translate(
                                    offset: Offset(0, 20 * (1 - value)),
                                    child: child,
                                  ),
                                );
                              },
                              child: Container(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                // ClipPath para la onda en la parte inferior
                                child: ClipPath(
                                  clipper: WaveClipperTwo(
                                    flip: true,
                                    reverse: false,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      16,
                                      16,
                                      48,
                                    ),
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Color(0xFF00ACC1),
                                          Color(0xFF006064),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            // Número de posición
                                            Container(
                                              width: 40,
                                              height: 40,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.white.withOpacity(
                                                  0.2,
                                                ),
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
                                            ),
                                            const SizedBox(width: 12),
                                            // Nombre y estrellas
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item['name'] ?? 'Usuario',
                                                    style: const TextStyle(
                                                      fontSize: 20,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Row(
                                                    children: List.generate(
                                                      5,
                                                      (starIndex) => Icon(
                                                        starIndex < starCount
                                                            ? Icons.star
                                                            : Icons.star_border,
                                                        color: Colors.yellow,
                                                        size: 20,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        // Barra de progreso
                                        LinearPercentIndicator(
                                          lineHeight: 10.0,
                                          percent: percentage,
                                          progressColor: progressColor,
                                          backgroundColor: Colors.white24,
                                          barRadius: const Radius.circular(16),
                                          animation: true,
                                          animationDuration: 800,
                                        ),
                                        const SizedBox(height: 8),
                                        // Detalles de puntuación y nivel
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
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
        ),
      ),
    );
  }
}
