import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:uapa_app/firebase/services/auth_service.dart';
import 'package:uapa_app/screens/densing/wave_clipper.dart';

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

  /// **Método para validar los campos antes de iniciar sesión**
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

  /// **Método para iniciar sesión con Firebase y redirigir según estado**
  void _login() async {
    if (!_validateFields()) return;

    setState(() => _isLoading = true);

    String? error = await _authService.loginUser(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    setState(() => _isLoading = false);

    if (error == null) {
      // Inicio de sesión exitoso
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
          _passwordError =
              error; // Mostrar el error en la contraseña por defecto
        }
      });
    }
  }

  /// **Mostrar diálogo para reenviar correo de verificación**
  void _showEmailVerificationDialog() {
    // Guarda el context actual del widget, que sabemos que está montado.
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
                              _emailError.isNotEmpty
                                  ? _emailError
                                  : null, // Mostrar error de correo
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorText:
                              _passwordError.isNotEmpty
                                  ? _passwordError
                                  : null, // Mostrar error de contraseña
                        ),
                      ),

                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            Navigator.pushNamed(context, '/forgotPassword');
                          },
                          child: const Text(
                            '¿Olvidaste tu contraseña?',
                            style: TextStyle(
                              color: Color.fromARGB(255, 6, 59, 84),
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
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
                      const SizedBox(height: 0),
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
