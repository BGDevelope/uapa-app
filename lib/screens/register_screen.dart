import 'package:flutter/material.dart';

/// Pantalla de registro elegante para la aplicación OrtoMind,
/// con un diseño de ola (wave) en la parte superior y un Card para el formulario.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Controladores para capturar la información del usuario
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  /// Método que simula el proceso de registro de usuario
  void _register() {
    String name = _nameController.text;
    String email = _emailController.text;
    String password = _passwordController.text;
    String confirmPassword = _confirmPasswordController.text;

    // Validación básica: verificar que las contraseñas coincidan
    if (password != confirmPassword) {
      print('Las contraseñas no coinciden');
      return;
    }
    // TODO: Implementar la lógica de registro (por ejemplo, utilizando AuthService)
    print('Nombre: $name, Email: $email, Contraseña: $password');
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      // Fondo principal en azul oscuro
      backgroundColor: const Color.fromARGB(255, 6, 59, 84),
      body: Stack(
        children: [
          // Forma ondulada amarilla en la parte superior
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
          // Contenido centrado con el formulario dentro de un Card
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
                      // Campo para ingresar el nombre completo
                      TextField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Nombre Completo',
                          prefixIcon: const Icon(Icons.person),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Campo para ingresar el correo electrónico
                      TextField(
                        controller: _emailController,
                        decoration: InputDecoration(
                          labelText: 'Correo Electrónico',
                          prefixIcon: const Icon(Icons.email),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      // Campo para ingresar la contraseña
                      TextField(
                        controller: _passwordController,
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: const Icon(Icons.lock),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 16),
                      // Campo para confirmar la contraseña
                      TextField(
                        controller: _confirmPasswordController,
                        decoration: InputDecoration(
                          labelText: 'Confirmar Contraseña',
                          prefixIcon: const Icon(Icons.lock),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        obscureText: true,
                      ),
                      const SizedBox(height: 24),
                      // Botón para enviar el registro
                      ElevatedButton(
                        onPressed: _register,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(double.infinity, 50),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: Colors.yellow[700],
                          foregroundColor: Colors.white,
                        ),
                        child: const Text(
                          'Registrarse',
                          style: TextStyle(fontSize: 18),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Botón para volver a la pantalla de login
                      TextButton(
                        onPressed: () {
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

/// Clipper personalizado para crear una ola (wave) en la parte inferior del contenedor.
class WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    // Iniciamos en la esquina superior izquierda
    final path = Path()..lineTo(0, size.height - 50);

    // Curva hacia la esquina superior derecha
    path.quadraticBezierTo(
      size.width * 0.5, // Punto de control (en el centro del ancho)
      size.height, // Llevamos la curva ligeramente hacia abajo
      size.width, // Final de la curva en la esquina derecha
      size.height - 50, // Con un offset de 50 hacia arriba
    );

    // Cerramos hacia la parte superior derecha
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
