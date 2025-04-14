import 'package:flutter/material.dart';
import 'package:uapa_app/screens/densing/wave_clipper.dart';
import 'package:uapa_app/firebase/services/auth_service.dart'; // Agregado para Firebase

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Add these variables at the top with other state variables
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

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

  void _register() async {
    if (_validateFields()) {
      setState(() {
        _isLoading = true;
      });

      // First check if email exists
      bool emailExists = await _authService.isEmailRegistered(
        _emailController.text.trim(),
      );

      if (emailExists) {
        setState(() {
          _isLoading = false;
        });

        // Show alert dialog for existing user
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text(
                'Usuario Existente',
                style: TextStyle(
                  color: Color(0xFF063B54),
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: const Text(
                'Este correo electrónico ya está registrado. Por favor, inicia sesión o utiliza otro correo.',
                style: TextStyle(fontSize: 16),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text(
                    'Aceptar',
                    style: TextStyle(
                      color: Color(0xFF063B54),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
        return;
      }

      // Continue with registration if email doesn't exist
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
        _showVerificationSnackbar();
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
                        shaderCallback:
                            (bounds) => const LinearGradient(
                              colors: [
                                Color(0xFF062F44),
                                Color.fromARGB(255, 209, 153, 11),
                              ],
                            ).createShader(bounds),
                        child: const Text(
                          'Registro',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Nombre Completo',
                          labelStyle: TextStyle(
                            color: const Color(0xFF062F44).withOpacity(0.7),
                          ),
                          prefixIcon: const Icon(
                            Icons.person,
                            color: Color(0xFF062F44),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFF062F44),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 209, 153, 11),
                              width: 2,
                            ),
                          ),
                          errorText: _nameError.isNotEmpty ? _nameError : null,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        onChanged: (value) => _validateFields(),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          labelText: 'Correo Electrónico',
                          labelStyle: TextStyle(
                            color: const Color(0xFF062F44).withOpacity(0.7),
                          ),
                          prefixIcon: const Icon(
                            Icons.email,
                            color: Color(0xFF062F44),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFF062F44),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 209, 153, 11),
                              width: 2,
                            ),
                          ),
                          errorText:
                              _emailError.isNotEmpty ? _emailError : null,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        keyboardType: TextInputType.emailAddress,
                        onChanged: (value) => _validateFields(),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _passwordController,
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          labelStyle: TextStyle(
                            color: const Color(0xFF062F44).withOpacity(0.7),
                          ),
                          prefixIcon: const Icon(
                            Icons.lock,
                            color: Color(0xFF062F44),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: const Color(0xFF062F44),
                            ),
                            onPressed:
                                () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFF062F44),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 209, 153, 11),
                              width: 2,
                            ),
                          ),
                          errorText:
                              _passwordError.isNotEmpty ? _passwordError : null,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        obscureText: _obscurePassword,
                        onChanged: (value) => _validateFields(),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _confirmPasswordController,
                        decoration: InputDecoration(
                          labelText: 'Confirmar Contraseña',
                          labelStyle: TextStyle(
                            color: const Color(0xFF062F44).withOpacity(0.7),
                          ),
                          prefixIcon: const Icon(
                            Icons.lock,
                            color: Color(0xFF062F44),
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: const Color(0xFF062F44),
                            ),
                            onPressed:
                                () => setState(
                                  () =>
                                      _obscureConfirmPassword =
                                          !_obscureConfirmPassword,
                                ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFF062F44),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color.fromARGB(255, 209, 153, 11),
                              width: 2,
                            ),
                          ),
                          errorText:
                              _confirmPasswordError.isNotEmpty
                                  ? _confirmPasswordError
                                  : null,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        obscureText: _obscureConfirmPassword,
                        onChanged: (value) => _validateFields(),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        height: 55,
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: const Color.fromARGB(
                                255,
                                209,
                                153,
                                11,
                              ).withOpacity(0.5),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _register,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color.fromARGB(
                              255,
                              209,
                              153,
                              11,
                            ),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 0,
                          ),
                          child:
                              _isLoading
                                  ? const CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 3,
                                  )
                                  : const Text(
                                    'Registrarse',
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
                        onPressed:
                            _isLoading ? null : () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF062F44),
                        ),
                        child: const Text(
                          '¿Ya tienes cuenta? Inicia Sesión',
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
