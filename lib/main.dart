import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:uapa_app/firebase_options.dart';
import 'package:uapa_app/screens/forgot_password_screen.dart';
import 'package:uapa_app/screens/home_screen.dart';
import 'package:uapa_app/screens/login_screen.dart';
import 'package:uapa_app/screens/welcome_screen.dart';
import 'package:uapa_app/screens/register_screen.dart';
import 'package:uapa_app/screens/tests/level_test_screen.dart';
import 'package:uapa_app/screens/tests/test_results_screen.dart';
import 'package:uapa_app/screens/pageView/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(OrtoMindApp());
}

class OrtoMindApp extends StatelessWidget {
  const OrtoMindApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OrtoMind',
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        fontFamily: 'FrankRuhlLibre',
      ),
      debugShowCheckedModeBanner: false,

      // Indica que la primera pantalla que se mostrará es la de Onboarding
      initialRoute: '/onboarding',

      routes: {
        // Ruta de onboarding
        '/onboarding': (context) => const OnboardingScreen(),

        // Ruta principal (por ejemplo, WelcomeScreen)
        '/': (context) => const WelcomeScreen(),

        // Rutas de login y registro
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(), // Pantalla principal
        // '/level_test': (context) => const LevelTestScreen(), // Nueva ruta
        '/test-results':
            (context) => TestResultsScreen(
              score: 0,
              totalQuestions: 20,
              level: '',
              userName: '',
            ), // Nueva ruta
        '/forgotPassword': (context) => const ForgotPasswordScreen(),
      },
    );
  }
}
