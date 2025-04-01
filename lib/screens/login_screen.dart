import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uapa_app/screens/densing/wave_clipper.dart';
import 'package:uapa_app/firebase/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String _emailError = '';
  String _passwordError = '';
  bool _isLoading = false;
  bool _obscurePassword = true;

  // Método para validar los campos antes de iniciar sesión
  bool _validateFields() {
    setState(() {
      _emailError =
          _emailController.text.isEmpty ? 'El correo es obligatorio' : '';
      _passwordError =
          _passwordController.text.isEmpty
              ? 'La contraseña es obligatoria'
              : '';
    });

    return _emailError.isEmpty && _passwordError.isEmpty;
  }

  // Método para iniciar sesión con Firebase y redirigir según estado
  void _login() async {
    if (!_validateFields()) return;

    setState(() => _isLoading = true);

    String? error = await _authService.loginUser(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    setState(() => _isLoading = false);

    if (error == null) {
      User? user = _authService.getCurrentUser();
      if (user != null) {
        if (!user.emailVerified) {
          _showEmailVerificationDialog();
        } else {
          bool hasCompletedTest = await _authService.hasUserCompletedTest(
            user.uid,
          );
          if (!hasCompletedTest) {
            Navigator.pushReplacementNamed(context, '/level_test');
          } else {
            Navigator.pushReplacementNamed(context, '/home');
          }
        }
      }
    } else {
      // Mostrar el error en la interfaz de usuario
      setState(() {
        if (error.contains("correo electrónico")) {
          _emailError = error;
          _passwordError = '';
        } else if (error.contains("contraseña")) {
          _passwordError = error;
          _emailError = '';
        } else {
          _passwordError = error;
        }
      });
    }
  }

  void _showEmailVerificationDialog() {
    final parentContext = context;

    showDialog(
      context: parentContext,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text("Verifica tu correo"),
          content: const Text(
            "Antes de iniciar sesión, debes verificar tu correo. ¿Quieres que reenviemos el correo de verificación?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Cancelar"),
            ),
            TextButton(
              onPressed: () async {
                // Cierra el diálogo usando el context del diálogo.
                Navigator.pop(dialogContext);

                // Ejecuta la acción de reenvío.
                String? error = await _authService.sendVerificationEmail();

                // Asegúrate de que el widget esté aún montado.
                if (!mounted) return;

                // Usa el parentContext para mostrar el SnackBar.
                if (error == null) {
                  ScaffoldMessenger.of(parentContext).showSnackBar(
                    const SnackBar(
                      content: Text("Correo de verificación reenviado."),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(parentContext).showSnackBar(
                    SnackBar(content: Text(error), backgroundColor: Colors.red),
                  );
                }
              },
              child: const Text("Reenviar correo"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF062F44),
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
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.fromARGB(255, 209, 153, 11),
                      Color.fromARGB(255, 209, 153, 11),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                elevation: 12,
                color: Colors.white.withOpacity(0.9),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [
                            Color(0xFF062F44),
                            Color.fromARGB(255, 209, 153, 11),
                          ],
                        ).createShader(bounds),
                        child: const Text(
                          'Iniciar Sesión',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Text fields remain the same but with updated decoration
                      TextField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          labelText: 'Correo Electrónico',
                          labelStyle: TextStyle(color: const Color(0xFF062F44).withOpacity(0.7)),
                          prefixIcon: const Icon(Icons.email, color: Color(0xFF062F44)),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFF062F44)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color.fromARGB(255, 209, 153, 11), width: 2),
                          ),
                          errorText: _emailError.isNotEmpty ? _emailError : null,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          labelStyle: TextStyle(color: const Color(0xFF062F44).withOpacity(0.7)),
                          prefixIcon: const Icon(Icons.lock, color: Color(0xFF062F44)),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword ? Icons.visibility_off : Icons.visibility,
                              color: const Color(0xFF062F44),
                            ),
                            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFF062F44)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color.fromARGB(255, 209, 153, 11), width: 2),
                          ),
                          errorText: _passwordError.isNotEmpty ? _passwordError : null,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.pushNamed(context, '/forgotPassword'),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF062F44),
                          ),
                          child: const Text(
                            '¿Olvidaste tu contraseña?',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        height: 55,
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: const Color.fromARGB(255, 209, 153, 11).withOpacity(0.5),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(255, 209, 153, 11),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 0,
                          ),
                          child: _isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 3,
                                )
                              : const Text(
                                  'Iniciar Sesión',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: _isLoading ? null : () => Navigator.pushNamed(context, '/register'),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF062F44),
                        ),
                        child: const Text(
                          '¿No tienes cuenta? Regístrate',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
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