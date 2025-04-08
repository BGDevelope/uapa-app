import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:uapa_app/firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:uapa_app/screens/home_screen.dart';
import 'package:uapa_app/screens/login_screen.dart';
import 'package:uapa_app/screens/welcome_screen.dart';
import 'package:uapa_app/screens/register_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uapa_app/screens/forgot_password_screen.dart';
import 'package:uapa_app/screens/tests/level_test_screen.dart';
import 'package:uapa_app/screens/tests/test_results_screen.dart';
import 'package:uapa_app/screens/pageView/onboarding_screen.dart';
import 'package:uapa_app/screens/progress/mod-orto/dictionary_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://tmodopkoxtalwidjppga.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRtb2RvcGtveHRhbHdpZGpwcGdhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDI3NDk5ODQsImV4cCI6MjA1ODMyNTk4NH0.QZYLorJuQHIhGSD_9r5Fqmksry0qmZDHk5UOxOJOw90',
    // debug: false,
  );

  runApp(const OrtoMindApp());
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
        fontFamily: 'Sigmar-Regular',
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontSize: 14),
          bodyMedium: TextStyle(fontSize: 12),
          titleLarge: TextStyle(fontSize: 18),
          titleMedium: TextStyle(fontSize: 16),
          titleSmall: TextStyle(fontSize: 14),
          labelLarge: TextStyle(fontSize: 14),
          labelMedium: TextStyle(fontSize: 12),
          labelSmall: TextStyle(fontSize: 10),
        ),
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
        '/level_test': (context) => const LevelTestScreen(), // Nueva ruta
        '/test-results': (context) => TestResultsScreen(), // Nueva ruta
        '/forgotPassword': (context) => const ForgotPasswordScreen(),
        '/dictionary': (context) => const DiccionarioApp(),
      },
    );
  }
}
