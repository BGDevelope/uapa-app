import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uapa_app/screens/home_screen.dart';
import 'package:uapa_app/screens/progress/mod-reading/lectura_quiz.dart';

class LecturaExerciseScreen extends StatefulWidget {
  final double initialProgress;

  const LecturaExerciseScreen({Key? key, required this.initialProgress})
    : super(key: key);

  @override
  _LecturaExerciseScreenState createState() => _LecturaExerciseScreenState();
}

class _LecturaExerciseScreenState extends State<LecturaExerciseScreen> {
  late List<bool> _exerciseCompletion;
  late List<bool> _isUnlocked;
  late Map<int, int> _levelStars;
  late ScrollController _scrollController;
  int _nextLevel = 0;
  double lecturaProgress = 0.0;
  int _lives = 5;
  DateTime? _nextLifeTime;
  Timer? _lifeTimer;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _levelStars = {};
    _exerciseCompletion = List<bool>.filled(100, false);
    _isUnlocked = List<bool>.filled(100, false);
    _isUnlocked[0] = true;
    _loadUserProgress();
  }

  Future<void> _loadUserProgress() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    DocumentSnapshot<Map<String, dynamic>> userProgress =
        await FirebaseFirestore.instance
            .collection('test_results')
            .doc(user.uid)
            .get();

    if (userProgress.exists) {
      Map<String, dynamic>? data = userProgress.data();
      if (data != null) {
        if (data.containsKey('reading_progress')) {
          Map<String, dynamic> readingProgress = Map<String, dynamic>.from(
            data['reading_progress'],
          );

          readingProgress.forEach((key, value) {
            if (key.startsWith('level_')) {
              int level = int.tryParse(key.substring(6)) ?? 0;
              if (level > 0 && level <= 100) {
                _exerciseCompletion[level - 1] = value['completed'] ?? false;
                if (value['stars'] != null) {
                  _levelStars[level] = value['stars'];
                }
                if (value['completed'] == true && level < 100) {
                  _isUnlocked[level] = true;
                }
              }
            }
          });
        }

        int completedLevels = _exerciseCompletion.where((e) => e).length;
        setState(() {
          lecturaProgress = completedLevels / 100.0;
        });
      }
    }
    setState(() {});
  }

  Future<void> _loadLives() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    DocumentSnapshot<Map<String, dynamic>> doc =
        await FirebaseFirestore.instance
            .collection('user_lives')
            .doc(user.uid)
            .get();

    if (doc.exists) {
      Map<String, dynamic> data = doc.data()!;
      setState(() {
        _lives = data['lives'] ?? 5;
        if (data['nextLifeTime'] != null) {
          _nextLifeTime = (data['nextLifeTime'] as Timestamp).toDate();
          _startLifeTimer();
        }
      });
    } else {
      // Initialize lives if not exists
      await FirebaseFirestore.instance
          .collection('user_lives')
          .doc(user.uid)
          .set({'lives': 5, 'nextLifeTime': null});
      setState(() {
        _lives = 5;
      });
    }
  }

  void _startLifeTimer() {
    _lifeTimer?.cancel();
    if (_nextLifeTime != null && _lives < 5) {
      _lifeTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_nextLifeTime!.isBefore(DateTime.now())) {
          _regenerateLife();
        }
      });
    }
  }

  Future<void> _regenerateLife() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (_lives < 5) {
      setState(() {
        _lives++;
        if (_lives < 5) {
          _nextLifeTime = DateTime.now().add(const Duration(minutes: 20));
        } else {
          _nextLifeTime = null;
        }
      });

      await FirebaseFirestore.instance
          .collection('user_lives')
          .doc(user.uid)
          .set({'lives': _lives, 'nextLifeTime': _nextLifeTime});
    }

    if (_lives >= 5) {
      _lifeTimer?.cancel();
    }
  }

  @override
  void dispose() {
    _lifeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final bool isSmallScreen = screenSize.width < 360;
    final double gridPadding = screenSize.width * 0.04;
    final double fontSize = screenSize.width * 0.04;
    final int crossAxisCount = isSmallScreen ? 4 : 5;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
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
        ),
        leading: Container(
          margin: EdgeInsets.all(screenSize.width * 0.02),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreen()),
                (route) => false,
              );
            },
          ),
        ),
        title: Text(
          'Ejercicios de Lectura',
          style: TextStyle(
            fontSize: screenSize.width * 0.06,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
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
              Container(
                margin: EdgeInsets.fromLTRB(
                  gridPadding,
                  screenSize.height * 0.02,
                  gridPadding,
                  screenSize.height * 0.03,
                ),
                padding: EdgeInsets.all(screenSize.width * 0.05),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.1),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(screenSize.width * 0.025),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE0A307).withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.trending_up,
                                color: const Color(0xFFE0A307),
                                size: screenSize.width * 0.06,
                              ),
                            ),
                            SizedBox(width: screenSize.width * 0.03),
                            Text(
                              'Tu Progreso',
                              style: TextStyle(
                                fontSize: fontSize * 1.2,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${(_exerciseCompletion.where((e) => e).length / 100 * 100).toInt()}%',
                          style: TextStyle(
                            fontSize: fontSize * 1.2,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFE0A307),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: screenSize.height * 0.02),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value:
                            _exerciseCompletion.where((e) => e).length / 100.0,
                        backgroundColor: Colors.white.withOpacity(0.1),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFFE0A307),
                        ),
                        minHeight: screenSize.height * 0.01,
                      ),
                    ),
                    SizedBox(height: screenSize.height * 0.02),
                    Text(
                      '${_exerciseCompletion.where((e) => e).length} de 100 niveles completados',
                      style: TextStyle(
                        fontSize: fontSize,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: gridPadding),
                  child: GridView.builder(
                    controller: _scrollController,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      childAspectRatio: isSmallScreen ? 0.85 : 0.88,
                      crossAxisSpacing: screenSize.width * 0.03,
                      mainAxisSpacing: screenSize.height * 0.02,
                    ),
                    itemCount: 100,
                    itemBuilder: (context, index) {
                      bool completed = _exerciseCompletion[index];
                      bool unlocked = _isUnlocked[index];
                      int stars = _levelStars[index + 1] ?? 0;

                      return GestureDetector(
                        onTap:
                            unlocked
                                ? () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => LecturaQuizScreen(
                                            level: index + 1,
                                          ),
                                    ),
                                  );
                                }
                                : null,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            vertical: screenSize.height * 0.01,
                            horizontal: screenSize.width * 0.02,
                          ),
                          decoration: BoxDecoration(
                            color:
                                completed
                                    ? const Color(0xFF2ECC71).withOpacity(0.15)
                                    : unlocked
                                    ? Colors.white.withOpacity(0.08)
                                    : Colors.white.withOpacity(0.03),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color:
                                  completed
                                      ? const Color(0xFF2ECC71).withOpacity(0.3)
                                      : unlocked
                                      ? Colors.white.withOpacity(0.1)
                                      : Colors.white.withOpacity(0.05),
                              width: 1,
                            ),
                            boxShadow:
                                unlocked
                                    ? [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.1),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                    : null,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    fontSize: screenSize.width * 0.045,
                                    fontWeight: FontWeight.bold,
                                    color:
                                        completed
                                            ? const Color(0xFF2ECC71)
                                            : unlocked
                                            ? Colors.white
                                            : Colors.white.withOpacity(0.3),
                                  ),
                                ),
                                SizedBox(height: screenSize.height * 0.005),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: List.generate(
                                    3,
                                    (starIndex) => Icon(
                                      Icons.star,
                                      size: screenSize.width * 0.035,
                                      color:
                                          starIndex < stars
                                              ? const Color(0xFFE0A307)
                                              : Colors.white.withOpacity(0.1),
                                    ),
                                  ),
                                ),
                                if (!unlocked) ...[
                                  SizedBox(height: screenSize.height * 0.005),
                                  Icon(
                                    Icons.lock,
                                    size: screenSize.width * 0.035,
                                    color: Colors.white38,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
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
