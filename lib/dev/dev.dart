// import 'dart:convert';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:uapa_app/firebase/services/openai/api_openai.dart';

// class OrtografiaQuizScreen extends StatefulWidget {
//   final int level;

//   const OrtografiaQuizScreen({Key? key, required this.level}) : super(key: key);

//   @override
//   _OrtografiaQuizScreenState createState() => _OrtografiaQuizScreenState();
// }

// class _OrtografiaExerciseScreenState extends State<OrtografiaExerciseScreen> {
//   late List<bool> _exerciseCompletion;
//   late List<bool> _isUnlocked;
//   List<int> _completedLevels = []; // 🔹 Lista de niveles completados

//   @override
//   void initState() {
//     super.initState();
//     _loadUserProgress();
//   }

//   /// 🔹 Cargar progreso desde Firebase
//   Future<void> _loadUserProgress() async {
//     User? user = FirebaseAuth.instance.currentUser;
//     if (user != null) {
//       DocumentSnapshot<Map<String, dynamic>> userDoc =
//           await FirebaseFirestore.instance
//               .collection('test_results')
//               .doc(user.uid)
//               .get();

//       if (userDoc.exists) {
//         _completedLevels = List<int>.from(
//           userDoc.data()?["completed_levels"] ?? [],
//         );
//       }

//       setState(() {
//         _exerciseCompletion = List<bool>.generate(
//           100,
//           (index) => _completedLevels.contains(index + 1),
//         );
//         _isUnlocked = List<bool>.generate(
//           100,
//           (index) => index == 0 || _exerciseCompletion[index - 1],
//         );
//       });
//     }
//   }

//   void _toggleExercise(int index) {
//     if (!_isUnlocked[index]) return;

//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (_) => OrtografiaQuizScreen(level: index + 1)),
//     ).then((result) {
//       if (result != null) _loadUserProgress(); // 🔄 Recargar progreso al volver
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Color(0xFF022B3A), Color(0xFF03434A)],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//         ),
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             // 🏆 Indicador de progreso
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(15),
//               ),
//               child: Column(
//                 children: [
//                   Text(
//                     'Progreso: ${_completedLevels.length} / 100 niveles',
//                     style: const TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 20),

//             // 🔢 Grid de niveles
//             Expanded(
//               child: GridView.builder(
//                 gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: 5,
//                   crossAxisSpacing: 12,
//                   mainAxisSpacing: 12,
//                 ),
//                 itemCount: 100,
//                 itemBuilder: (context, index) {
//                   bool completed = _exerciseCompletion[index];
//                   bool unlocked = _isUnlocked[index];

//                   return GestureDetector(
//                     onTap: () => _toggleExercise(index),
//                     child: AnimatedContainer(
//                       duration: const Duration(milliseconds: 300),
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color:
//                             completed
//                                 ? const Color(
//                                   0xFF21BF73,
//                                 ) // ✅ Verde si completado
//                                 : unlocked
//                                 ? Colors.white.withOpacity(
//                                   0.9,
//                                 ) // 🔓 Normal si desbloqueado
//                                 : Colors.grey.withOpacity(
//                                   0.5,
//                                 ), // 🚫 Gris si bloqueado
//                         border: Border.all(
//                           color:
//                               completed
//                                   ? Colors.transparent
//                                   : unlocked
//                                   ? Colors.black26
//                                   : Colors.grey,
//                           width: 2,
//                         ),
//                       ),
//                       child: Center(
//                         child: Text(
//                           '${index + 1}',
//                           style: TextStyle(
//                             fontSize: 18,
//                             color:
//                                 completed
//                                     ? Colors.white
//                                     : unlocked
//                                     ? Colors.black87
//                                     : Colors.grey,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
