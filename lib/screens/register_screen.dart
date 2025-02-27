import 'package:flutter/material.dart';
import 'package:uapa_app/screens/densing/wave_clipper.dart';
import 'package:uapa_app/firebase/services/auth_service.dart'; // Agregado para Firebase

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Instanciación del servicio de autenticación de Firebase
  final AuthService _authService = AuthService();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  String _nameError = '';
  String _emailError = '';
  String _passwordError = '';
  String _confirmPasswordError = '';
  bool _isLoading = false;

  /// Método que valida los datos en tiempo real y al presionar el botón
  bool _validateFields() {
    setState(() {
      _nameError =
          _nameController.text.isEmpty ? 'El nombre es obligatorio' : '';
      _emailError = _validateEmail(_emailController.text);
      _passwordError = _validatePassword(_passwordController.text);
      _confirmPasswordError =
          _passwordController.text != _confirmPasswordController.text
              ? 'Las contraseñas no coinciden'
              : '';
    });
    return _nameError.isEmpty &&
        _emailError.isEmpty &&
        _passwordError.isEmpty &&
        _confirmPasswordError.isEmpty;
  }

  /// Valida el formato del correo electrónico
  String _validateEmail(String email) {
    if (email.isEmpty) return 'El correo es obligatorio';
    if (!RegExp(
      r"^[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z0-9-.]+$",
    ).hasMatch(email)) {
      return 'Correo no válido';
    }
    // Se elimina la validación del fakeDatabase, ya que usaremos Firebase.
    return '';
  }

  /// Valida la contraseña
  String _validatePassword(String password) {
    if (password.isEmpty) return 'La contraseña es obligatoria';
    if (password.length < 6) return 'Debe tener al menos 6 caracteres';
    return '';
  }

  /// Método que registra al usuario utilizando Firebase
  void _register() async {
    if (_validateFields()) {
      setState(() {
        _isLoading = true;
      });

      // Llamada al método de registro de Firebase
      String? error = await _authService.registerUser(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        userLevel: '',
      );

      setState(() {
        _isLoading = false;
      });

      if (error == null) {
        _showVerificationSnackbar(); // Mostrar mensaje de verificación
      } else {
        setState(() {
          _emailError = error;
        });
      }
    }
  }

  /// Método que muestra el SnackBar indicando que verifique su correo
  void _showVerificationSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.email, color: Colors.white, size: 24),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                "Cuenta creada con éxito. Por favor, verifica tu correo antes de iniciar sesión.",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.blueAccent,
        behavior: SnackBarBehavior.floating,
        elevation: 6.0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 5),
      ),
    );

    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        Navigator.pop(context); // Regresar a la pantalla de login
      }
    });
  }

  /// Método que muestra el SnackBar y redirige a login después de 3 segundos
  // void _showSuccessSnackbar() {
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     SnackBar(
  //       content: Row(
  //         children: [
  //           const Icon(
  //             Icons.check_circle,
  //             color: Color.fromARGB(255, 255, 255, 255),
  //             size: 24,
  //           ),
  //           const SizedBox(width: 8),
  //           const Text(
  //             "Cuenta registrada correctamente",
  //             style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
  //           ),
  //           const Spacer(),
  //           GestureDetector(
  //             onTap: () {
  //               ScaffoldMessenger.of(context).hideCurrentSnackBar();
  //             },
  //             child: const Icon(
  //               Icons.close,
  //               color: Color.fromARGB(255, 255, 255, 255),
  //             ),
  //           ),
  //         ],
  //       ),
  //       backgroundColor: const Color.fromARGB(218, 14, 228, 25),
  //       behavior: SnackBarBehavior.floating,
  //       elevation: 6.0,
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  //       duration: const Duration(seconds: 3),
  //     ),
  //   );

  //   Future.delayed(const Duration(seconds: 3), () {
  //     if (mounted) {
  //       Navigator.pop(context);
  //     }
  //   });
  // }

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
                        'Registro',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: const Color.fromARGB(255, 6, 59, 84),
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Nombre Completo',
                          prefixIcon: const Icon(Icons.person),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorText: _nameError.isNotEmpty ? _nameError : null,
                        ),
                        onChanged: (value) => _validateFields(),
                      ),
                      const SizedBox(height: 16),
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
                        onChanged: (value) => _validateFields(),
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
                        onChanged: (value) => _validateFields(),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _confirmPasswordController,
                        decoration: InputDecoration(
                          labelText: 'Confirmar Contraseña',
                          prefixIcon: const Icon(Icons.lock),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          errorText:
                              _confirmPasswordError.isNotEmpty
                                  ? _confirmPasswordError
                                  : null,
                        ),
                        obscureText: true,
                        onChanged: (value) => _validateFields(),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _isLoading ? null : _register,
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
                                  'Registrarse',
                                  style: TextStyle(fontSize: 18),
                                ),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed:
                            _isLoading
                                ? null
                                : () {
                                  Navigator.pop(context);
                                },
                        child: const Text(
                          '¿Ya tienes cuenta? Inicia Sesión',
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
