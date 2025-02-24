import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uapa_app/screens/archive/database.dart';
import 'package:flutter_custom_clippers/flutter_custom_clippers.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  XFile? _profileImage;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = await getLoggedInUser();
    if (user != null) {
      setState(() {
        _nameController.text = user['name'] ?? "";
        if (user['avatarUrl'] != null &&
            user['avatarUrl'].toString().isNotEmpty) {
          _profileImage = XFile(user['avatarUrl']);
        }
      });
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      // Evict del caché la imagen seleccionada para forzar su actualización.
      await FileImage(File(image.path)).evict();
      setState(() {
        _profileImage = image;
      });
    }
  }

  Future<void> _updateUserData() async {
    final user = await getLoggedInUser();
    if (user != null) {
      // Creamos una copia del usuario actual para actualizar sin perder datos previos
      Map<String, dynamic> updatedUser = Map.from(user);
      updatedUser['name'] = _nameController.text;
      if (_passwordController.text.isNotEmpty) {
        updatedUser['password'] = _passwordController.text;
      }
      if (_profileImage != null) {
        updatedUser['avatarUrl'] = _profileImage!.path;
      }
      // Si el usuario es nuevo, lo marcamos como no nuevo para que no se le pida llenar el test
      if (updatedUser['isFirstTime'] == true) {
        updatedUser['isFirstTime'] = false;
      }
      // Actualizamos el usuario en fakeDatabase usando el correo (único)
      int index = fakeDatabase.indexWhere(
        (element) => element['email'] == user['email'],
      );
      if (index != -1) {
        fakeDatabase[index] = {...fakeDatabase[index], ...updatedUser};
      } else {
        fakeDatabase.add(updatedUser);
      }
      await saveDatabase();
      await saveLoggedInUser(updatedUser);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.check_circle_outline, color: Colors.white),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  '¡Información ha sido actualizada con éxito!.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: const Color.fromARGB(126, 4, 206, 189),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          duration: const Duration(seconds: 4),
          elevation: 6,
        ),
      );

      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    // Definición de colores usando tonos oscuros y un degradado superior
    const Color primaryColor = Color(0xFF1565C0);
    const Color darkBackground = Color(0xFF063B54);

    return Scaffold(
      backgroundColor: darkBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Ajustes de Usuario',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Fondo superior degradado con clip elegante
          ClipPath(
            clipper: WaveClipperTwo(flip: false),
            child: Container(
              height: size.height * 0.30,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color.fromARGB(255, 216, 172, 12),
                    Color.fromARGB(255, 221, 175, 11),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          // Fondo para el resto del contenido (oscuro)
          Positioned.fill(
            top: size.height * 0.30,
            child: Container(color: darkBackground),
          ),
          // Contenido con scroll
          SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.only(
                top: size.height * 0.15,
                left: 16,
                right: 16,
                bottom: 40,
              ),
              child: Column(
                children: [
                  // Imagen de perfil con sombra, forzando la reconstrucción con una key única
                  Center(
                    child: GestureDetector(
                      onTap: _pickImage,
                      child: Container(
                        width: 130,
                        height: 130,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          key: ValueKey(_profileImage?.path ?? 'default'),
                          radius: 65,
                          backgroundColor: Colors.grey[800],
                          backgroundImage:
                              (_profileImage != null)
                                  ? FileImage(File(_profileImage!.path))
                                  : null,
                          child:
                              (_profileImage == null)
                                  ? Icon(
                                    Icons.camera_alt,
                                    color: primaryColor,
                                    size: 30,
                                  )
                                  : null,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                  // Tarjeta del formulario elegante con fondo transparente y sombras
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: const Color.fromARGB(
                            255,
                            236,
                            206,
                            52,
                          ).withOpacity(0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Campo de Nombre con estilo moderno y texto claro
                        TextField(
                          controller: _nameController,
                          style: const TextStyle(
                            color: Color.fromARGB(255, 0, 0, 0),
                          ),
                          decoration: InputDecoration(
                            labelText: 'Nombre',
                            labelStyle: const TextStyle(
                              color: Color.fromARGB(255, 0, 0, 0),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            prefixIcon: Icon(
                              Icons.person,
                              color: const Color.fromARGB(255, 3, 65, 79),
                            ),
                            filled: true,
                            fillColor: const Color.fromARGB(255, 255, 255, 255),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Campo de Contraseña con diseño minimalista
                        TextField(
                          controller: _passwordController,
                          obscureText: true,
                          style: const TextStyle(
                            color: Color.fromARGB(255, 0, 0, 0),
                          ),
                          decoration: InputDecoration(
                            labelText: 'Nueva Contraseña',
                            labelStyle: const TextStyle(
                              color: Color.fromARGB(255, 0, 0, 0),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            prefixIcon: Icon(
                              Icons.lock,
                              color: const Color.fromARGB(255, 1, 78, 101),
                            ),
                            filled: true,
                            fillColor: const Color.fromARGB(255, 255, 255, 255),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 30),
                        // Botón de actualización con efecto elegante y consistente
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _updateUserData,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color.fromARGB(
                                255,
                                199,
                                160,
                                2,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 5,
                              shadowColor: const Color.fromARGB(
                                255,
                                191,
                                147,
                                2,
                              ).withOpacity(0.4),
                            ),
                            child: const Text(
                              'Actualizar Datos',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                                color: Color.fromARGB(255, 255, 255, 255),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
