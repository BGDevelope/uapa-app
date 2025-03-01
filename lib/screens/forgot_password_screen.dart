import 'package:flutter/material.dart';
import 'package:uapa_app/firebase/services/auth_service.dart';
import 'package:uapa_app/screens/densing/wave_clipper.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  _ForgotPasswordScreenState createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _emailController = TextEditingController();

  String _emailError = '';
  bool _isLoading = false;

  /// Valida el formato del correo electrónico
  String _validateEmail(String email) {
    if (email.isEmpty) return 'El correo es obligatorio';
    if (!RegExp(
      r"^[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z0-9-.]+$",
    ).hasMatch(email)) {
      return 'Correo no válido';
    }
    return '';
  }

  void checkEmail() async {
    bool exists = await _authService.isEmailRegistered(_emailController.text);
    print("El correo ${_emailController.text} está registrado: $exists");
  }

  /// Envía la solicitud de recuperación de contraseña solo si el correo existe
  void _resetPassword() async {
    setState(() {
      _emailError = _validateEmail(_emailController.text.trim());
      checkEmail();
    });
    if (_emailError.isNotEmpty) return;

    setState(() {
      _isLoading = true;
    });

    String? error = await _authService.resetPassword(
      email: _emailController.text.trim(),
    );

    setState(() {
      _isLoading = false;
    });

    if (error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Correo de recuperación enviado, revisa tu bandeja de entrada.",
          ),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      setState(() {
        _emailError = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 6, 59, 84),
      body: Stack(
        children: [
          // Olas superiores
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
                    colors: [
                      Color.fromARGB(255, 224, 163, 7),
                      Color.fromARGB(255, 250, 190, 60),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),

          // Contenido principal
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Card(
                elevation: 12,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      colors: [
                        Colors.white,
                        Color.fromARGB(255, 240, 240, 240),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Recuperar Contraseña',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey.shade800,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Campo de correo
                        TextField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.white,
                            labelText: 'Correo Electrónico',
                            labelStyle: TextStyle(color: Colors.grey.shade800),
                            prefixIcon: Icon(
                              Icons.email,
                              color: Colors.grey.shade800,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            errorText:
                                _emailError.isNotEmpty ? _emailError : null,
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),

                        // Enlace de "Iniciar sesión" alineado a la derecha
                        const SizedBox(height: 0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed:
                                  _isLoading
                                      ? null
                                      : () {
                                        Navigator.pop(context);
                                      },
                              child: Text(
                                'Iniciar sesión',
                                style: TextStyle(
                                  color: const Color.fromARGB(255, 6, 59, 84),
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 0),

                        // Botón de enviar
                        ElevatedButton(
                          onPressed: _isLoading ? null : _resetPassword,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 5,
                            backgroundColor: Colors.transparent,
                            shadowColor: const Color.fromARGB(
                              255,
                              218,
                              159,
                              12,
                            ),
                            padding: EdgeInsets.zero,
                          ).copyWith(
                            foregroundColor: MaterialStateProperty.all(
                              Colors.white,
                            ),
                            padding: MaterialStateProperty.all(EdgeInsets.zero),
                          ),
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color.fromARGB(255, 218, 159, 12),
                                  Color.fromARGB(255, 232, 178, 45),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Container(
                              alignment: Alignment.center,
                              constraints: const BoxConstraints(minHeight: 50),
                              child:
                                  _isLoading
                                      ? const CircularProgressIndicator(
                                        color: Color.fromARGB(255, 180, 133, 4),
                                        strokeWidth: 4,
                                      )
                                      : const Text(
                                        'Enviar Correo',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                            ),
                          ),
                        ),
                      ],
                    ),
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
