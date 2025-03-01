// import 'package:flutter/material.dart';
// import 'package:uapa_app/screens/archive/database.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:percent_indicator/circular_percent_indicator.dart';

// class ProgressScreen extends StatefulWidget {
//   const ProgressScreen({Key? key}) : super(key: key);

//   @override
//   _ProgressScreenState createState() => _ProgressScreenState();
// }

// class _ProgressScreenState extends State<ProgressScreen> {
//   double lecturaProgress = 0.0;
//   double ortografiaProgress = 0.0;
//   String lecturaLevel = "No evaluado";
//   String ortografiaLevel = "No evaluado";

//   @override
//   void initState() {
//     super.initState();
//     _loadUserProgress();
//   }

//   Future<void> _loadUserProgress() async {
//     final user = await getLoggedInUser();
//     final prefs = await SharedPreferences.getInstance();

//     if (user != null) {
//       setState(() {
//         ortografiaLevel = user['level'] ?? "No evaluado";
//         lecturaLevel = _mapTestLevel(ortografiaLevel);

//         ortografiaProgress = 0.0;
//         lecturaProgress = 0.0;
//       });

//       await prefs.setDouble('ortografia_progress', 0.0);
//       await prefs.setDouble('lectura_progress', 0.0);
//     }
//   }

//   String _mapTestLevel(String? level) {
//     if (level == null || level.trim().isEmpty) return 'No evaluado';

//     String cleanedLevel = level.toLowerCase().trim();
//     if (cleanedLevel == 'básico') return 'Básico';
//     if (cleanedLevel == 'intermedio') return 'Básico';
//     if (cleanedLevel == 'avanzado') return 'Intermedio';

//     return 'No evaluado';
//   }

//   Future<void> _saveProgress(String module, double progress) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setDouble(module, progress);
//     setState(() {
//       if (module == 'ortografia_progress') {
//         ortografiaProgress = progress;
//       } else if (module == 'lectura_progress') {
//         lecturaProgress = progress;
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color.fromARGB(255, 6, 59, 84),
//       body: SafeArea(
//         child: Column(
//           children: [
//             // Nueva sección con frase motivacional y barra de progreso
//             Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 children: [
//                   Text(
//                     "¡El conocimiento es poder! Sigue avanzando en tu aprendizaje.",
//                     textAlign: TextAlign.center,
//                     style: const TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white70,
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   LinearProgressIndicator(
//                     value: (lecturaProgress + ortografiaProgress) / 2,
//                     backgroundColor: Colors.white24,
//                     valueColor: const AlwaysStoppedAnimation<Color>(
//                       Color.fromARGB(255, 224, 163, 7), // Dorado elegante
//                     ),
//                     minHeight: 8,
//                   ),
//                 ],
//               ),
//             ),

//             Expanded(
//               child: Center(
//                 child: SingleChildScrollView(
//                   child: ConstrainedBox(
//                     constraints: BoxConstraints(
//                       maxWidth: 380,
//                       minHeight: MediaQuery.of(context).size.height - 400,
//                     ),
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         _buildModuleCard(
//                           title: "Mod. Lectura",
//                           progress: lecturaProgress,
//                           level: lecturaLevel,
//                           progressKey: 'lectura_progress',
//                         ),
//                         const SizedBox(height: 50),
//                         _buildModuleCard(
//                           title: "Mod. Ortografía",
//                           progress: ortografiaProgress,
//                           level: ortografiaLevel,
//                           progressKey: 'ortografia_progress',
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),

//             Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: SizedBox(
//                 width: double.infinity,
//                 height: 50,
//                 child: ElevatedButton(
//                   onPressed: () {},
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color.fromARGB(255, 224, 163, 7),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                   child: const Text(
//                     "Modo desafío",
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildModuleCard({
//     required String title,
//     required double progress,
//     required String level,
//     required String progressKey,
//   }) {
//     return Card(
//       color: const Color.fromARGB(90, 3, 71, 88), // Azul marino oscuro
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       elevation: 4,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Row(
//           children: [
//             CircularPercentIndicator(
//               radius: 50.0,
//               lineWidth: 10.0,
//               percent: progress,
//               center: Text(
//                 "${(progress * 100).toStringAsFixed(0)}%",
//                 style: const TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//               progressColor: const Color.fromARGB(
//                 255,
//                 224,
//                 163,
//                 7,
//               ), // Dorado elegante
//               backgroundColor: Colors.white24,
//               circularStrokeCap: CircularStrokeCap.round,
//             ),
//             const SizedBox(width: 16),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     title,
//                     style: const TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                   Text(
//                     "Nivel $level",
//                     style: const TextStyle(fontSize: 16, color: Colors.white70),
//                   ),
//                   const SizedBox(height: 10),
//                   ElevatedButton(
//                     onPressed: () async {
//                       double newProgress = (progress + 0.1).clamp(0.0, 1.0);
//                       await _saveProgress(progressKey, newProgress);
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color.fromARGB(255, 224, 163, 7),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                     ),
//                     child: const Text(
//                       "Completar ejercicio",
//                       style: TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
