import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:uapa_app/screens/archive/database.dart';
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
    loadDatabase();

    // removeAllUsers();
    showAllSharedPreferences();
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

      showAllSharedPreferences();

      await Future.delayed(const Duration(seconds: 2));

      await loadDatabase();

      final userIndex = fakeDatabase.indexWhere(
        (user) => user['email'] == _emailController.text.trim(),
      );

      setState(() {
        _isLoading = false;
      });

      if (userIndex != -1) {
        final user = fakeDatabase[userIndex];

        if (user['password'] == _passwordController.text) {
          await _saveUserSession(user);

          if (user['isFirstTime'] == true) {
            fakeDatabase[userIndex]['isFirstTime'] = false;
            await saveDatabase();

            Navigator.pushReplacementNamed(context, '/level_test');
          } else {
            Navigator.pushReplacementNamed(context, '/home');
          }
        } else {
          setState(() {
            _passwordError = 'Contraseña incorrecta';
          });
        }
      } else {
        setState(() {
          _emailError = 'Correo no registrado';
        });
      }
    }
  }

  /// Guardar sesión del usuario en `SharedPreferences`
  Future<void> _saveUserSession(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('loggedInUser', jsonEncode(user));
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
                      const Text(
                        'Iniciar Sesión',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 6, 59, 84),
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
