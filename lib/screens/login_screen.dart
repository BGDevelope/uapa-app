import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:uapa_app/screens/archive/database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uapa_app/screens/densing/wave_clipper.dart';
// ignore_for_file: use_build_context_synchronously

/// Función para generar la clave única para cada usuario
String testCompletedKey(String email) => 'test_completed_${email.trim()}';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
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

          final prefs = await SharedPreferences.getInstance();
          // Usamos una clave única para este usuario
          final String key = testCompletedKey(user['email']);

          // Si el usuario es nuevo, forzamos test_completed a false y actualizamos el usuario
          if (user['isFirstTime'] == true) {
            await prefs.setBool(key, false);
            fakeDatabase[userIndex]['isFirstTime'] = false;
            await saveDatabase();
            Navigator.pushReplacementNamed(context, '/level_test');
          } else {
            // Para un usuario ya existente, se lee el valor asociado a su clave única
            bool testCompleted = prefs.getBool(key) ?? false;
            print(
              "Valor de test_completed para ${user['email']}: $testCompleted",
            );

            if (testCompleted) {
              Navigator.pushReplacementNamed(context, '/home');
            } else {
              Navigator.pushReplacementNamed(context, '/level_test');
            }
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


// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:uapa_app/screens/densing/wave_clipper.dart';
// import 'package:uapa_app/screens/services/auth_service.dart';

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   _LoginScreenState createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();

//   String _emailError = '';
//   String _passwordError = '';
//   bool _isLoading = false;

//   final AuthService _authService = AuthService();

//   /// Guarda la sesión del usuario en SharedPreferences
//   Future<void> _saveUserSession(Map<String, dynamic> user) async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString('loggedInUser', jsonEncode(user));
//   }

//   /// Método para validar y realizar el login mediante el backend
//   void _login() async {
//     setState(() {
//       _emailError =
//           _emailController.text.isEmpty ? 'El correo es obligatorio' : '';
//       _passwordError =
//           _passwordController.text.isEmpty
//               ? 'La contraseña es obligatoria'
//               : '';
//     });

//     if (_emailError.isNotEmpty || _passwordError.isNotEmpty) return;

//     setState(() {
//       _isLoading = true;
//     });

//     // Llama al backend para autenticar al usuario
//     final response = await _authService.login(
//       _emailController.text.trim(),
//       _passwordController.text,
//     );

//     setState(() {
//       _isLoading = false;
//     });

//     if (response != null) {
//       // Suponiendo que el backend devuelve la información del usuario en la clave 'user'
//       final user = response['user'] ?? response;
//       await _saveUserSession(user);

//       // Puedes personalizar la navegación según la lógica de tu app.
//       // Por ejemplo, si el test ya se completó, ir a '/home', sino a '/level_test'
//       Navigator.pushReplacementNamed(context, '/home');
//     } else {
//       setState(() {
//         _passwordError = 'Correo o contraseña incorrectos';
//       });
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Error en el login. Intenta de nuevo.')),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final size = MediaQuery.of(context).size;

//     return Scaffold(
//       backgroundColor: const Color.fromARGB(255, 6, 59, 84),
//       body: Stack(
//         children: [
//           Positioned(
//             top: 0,
//             left: 0,
//             right: 0,
//             child: ClipPath(
//               clipper: WaveClipper(),
//               child: Container(
//                 height: size.height * 0.4,
//                 color: const Color.fromARGB(255, 224, 163, 7),
//               ),
//             ),
//           ),
//           Center(
//             child: SingleChildScrollView(
//               padding: const EdgeInsets.symmetric(horizontal: 24),
//               child: Card(
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 elevation: 8,
//                 child: Padding(
//                   padding: const EdgeInsets.all(24),
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       const Text(
//                         'Iniciar Sesión',
//                         style: TextStyle(
//                           fontSize: 28,
//                           fontWeight: FontWeight.bold,
//                           color: Color.fromARGB(255, 6, 59, 84),
//                         ),
//                       ),
//                       const SizedBox(height: 24),
//                       TextField(
//                         controller: _emailController,
//                         decoration: InputDecoration(
//                           labelText: 'Correo Electrónico',
//                           prefixIcon: const Icon(Icons.email),
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           errorText:
//                               _emailError.isNotEmpty ? _emailError : null,
//                         ),
//                         keyboardType: TextInputType.emailAddress,
//                       ),
//                       const SizedBox(height: 16),
//                       TextField(
//                         controller: _passwordController,
//                         decoration: InputDecoration(
//                           labelText: 'Contraseña',
//                           prefixIcon: const Icon(Icons.lock),
//                           border: OutlineInputBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           errorText:
//                               _passwordError.isNotEmpty ? _passwordError : null,
//                         ),
//                         obscureText: true,
//                       ),
//                       const SizedBox(height: 24),
//                       ElevatedButton(
//                         onPressed: _isLoading ? null : _login,
//                         style: ElevatedButton.styleFrom(
//                           minimumSize: const Size(double.infinity, 50),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           backgroundColor: const Color.fromARGB(
//                             255,
//                             218,
//                             159,
//                             12,
//                           ),
//                           foregroundColor: Colors.white,
//                         ),
//                         child:
//                             _isLoading
//                                 ? const CircularProgressIndicator(
//                                   color: Color.fromARGB(255, 180, 133, 4),
//                                   strokeWidth: 4,
//                                 )
//                                 : const Text(
//                                   'Iniciar Sesión',
//                                   style: TextStyle(fontSize: 18),
//                                 ),
//                       ),
//                       const SizedBox(height: 16),
//                       TextButton(
//                         onPressed:
//                             _isLoading
//                                 ? null
//                                 : () {
//                                   Navigator.pushNamed(context, '/register');
//                                 },
//                         child: const Text(
//                           '¿No tienes cuenta? Regístrate',
//                           style: TextStyle(
//                             color: Color.fromARGB(255, 6, 59, 84),
//                             fontSize: 16,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

