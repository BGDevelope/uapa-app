import 'package:flutter/material.dart';
import 'package:uapa_app/screens/archive/database.dart'; // Importamos la base de datos
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uapa_app/screens/densing/wave_clipper.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String _emailError = '';
  String _passwordError = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    loadDatabase(); // Cargar la base de datos al abrir la app
  }

  /// Método para validar el inicio de sesión
  void _login() async {
    setState(() {
      _emailError =
          _emailController.text.isEmpty ? 'El correo es obligatorio' : '';
      _passwordError =
          _passwordController.text.isEmpty
              ? 'La contraseña es obligatoria'
              : '';
    });

    if (_emailError.isEmpty && _passwordError.isEmpty) {
      setState(() {
        _isLoading = true;
      });

      await Future.delayed(const Duration(seconds: 2));

      // Buscar usuario en la base de datos
      final user = fakeDatabase.firstWhere(
        (user) => user['email'] == _emailController.text.trim(),
        orElse: () => {},
      );

      setState(() {
        _isLoading = false;
      });

      if (user.isNotEmpty && user['password'] == _passwordController.text) {
        _saveUserSession(user['email']); // Guardamos la sesión del usuario

        if (user['isFirstTime'] == true) {
          // Si es la primera vez, lo enviamos al test de nivel
          Navigator.pushReplacementNamed(context, '/level_test');
        } else {
          // Si ya ha iniciado sesión antes, lo llevamos al home
          Navigator.pushReplacementNamed(context, '/home');
        }
      } else {
        setState(() {
          _emailError = user.isEmpty ? 'Correo no registrado' : '';
          _passwordError = user.isNotEmpty ? 'Contraseña incorrecta' : '';
        });
      }
    }
  }

  /// Guardar sesión del usuario en `SharedPreferences`
  Future<void> _saveUserSession(String email) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString(
      'loggedInUser',
      email,
    ); // Guardamos el correo del usuario logueado
  }

  /// Método que muestra el SnackBar y redirige a la pantalla principal o test de nivel
  void _showSuccessSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 24),
            const SizedBox(width: 8),
            const Text(
              "Inicio de sesión exitoso",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
              child: const Icon(Icons.close, color: Colors.white),
            ),
          ],
        ),
        backgroundColor: const Color.fromARGB(255, 6, 167, 75),
        behavior: SnackBarBehavior.floating,
        elevation: 6.0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 6, 59, 84),
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipPath(
              clipper: WaveClipper(),
              child: Container(
                height: size.height * 0.4,
                color: const Color.fromARGB(255, 224, 163, 7),
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 8,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Iniciar Sesión',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: const Color.fromARGB(255, 6, 59, 84),
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          labelText: 'Correo Electrónico',
                          prefixIcon: const Icon(Icons.email),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorText:
                              _emailError.isNotEmpty ? _emailError : null,
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _passwordController,
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: const Icon(Icons.lock),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorText:
                              _passwordError.isNotEmpty ? _passwordError : null,
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _login,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: const Color.fromARGB(
                            255,
                            218,
                            159,
                            12,
                          ),
                          foregroundColor: Colors.white,
                        ),
                        child:
                            _isLoading
                                ? const CircularProgressIndicator(
                                  color: Color.fromARGB(255, 180, 133, 4),
                                  strokeWidth: 4,
                                )
                                : const Text(
                                  'Iniciar Sesión',
                                  style: TextStyle(fontSize: 18),
                                ),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed:
                            _isLoading
                                ? null
                                : () {
                                  Navigator.pushNamed(context, '/register');
                                },
                        child: const Text(
                          '¿No tienes cuenta? Regístrate',
                          style: TextStyle(
                            color: Color.fromARGB(255, 6, 59, 84),
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
