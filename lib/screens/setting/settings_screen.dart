import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
// import 'package:firebase_auth/firebase_auth.dart';
import 'package:uapa_app/firebase/services/auth_service.dart';
import 'package:flutter_custom_clippers/flutter_custom_clippers.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  XFile? _profileImage;
  String? _profileImageUrl;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  /// Cargar datos del usuario desde Firebase
  Future<void> _loadUserData() async {
    var userData = await _authService.getUserData();
    if (userData != null) {
      setState(() {
        _nameController.text = userData['name'] ?? "";
        _profileImageUrl = userData['avatarUrl'];
        _isLoading = false;
      });
    }
  }

  /// Seleccionar imagen desde la galería
  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _profileImage = image;
      });
    }
  }

  /// Guardar cambios en Firebase
  Future<void> _updateUserData() async {
    setState(() => _isLoading = true);

    String name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("El nombre no puede estar vacío")),
      );
      return;
    }

    String? imageUrl = _profileImageUrl;

    if (_profileImage != null) {
      File imageFile = File(_profileImage!.path);
      imageUrl = await _authService.uploadProfileImage(imageFile);
    }

    await _authService.updateUserProfile(name: name, imageUrl: imageUrl);

    // Cambiar la contraseña si el usuario ha ingresado una nueva
    if (_passwordController.text.isNotEmpty) {
      String? error = await _authService.updateUserPassword(
        _passwordController.text,
      );
      if (error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
      }
    }

    setState(() => _isLoading = false);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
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
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Stack(
                children: [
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
                  Positioned.fill(
                    top: size.height * 0.30,
                    child: Container(color: darkBackground),
                  ),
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
                          Center(
                            child: GestureDetector(
                              onTap: _pickImage,
                              child: CircleAvatar(
                                radius: 65,
                                backgroundColor: Colors.grey[800],
                                backgroundImage:
                                    _profileImage != null
                                        ? FileImage(File(_profileImage!.path))
                                        : _profileImageUrl != null
                                        ? NetworkImage(_profileImageUrl!)
                                            as ImageProvider
                                        : null,
                                child:
                                    _profileImage == null &&
                                            _profileImageUrl == null
                                        ? const Icon(
                                          Icons.camera_alt,
                                          size: 30,
                                          color: primaryColor,
                                        )
                                        : null,
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          TextField(
                            controller: _nameController,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              labelText: 'Nombre',
                              labelStyle: const TextStyle(color: Colors.white),
                              prefixIcon: const Icon(
                                Icons.person,
                                color: Colors.white,
                              ),
                              filled: true,
                              fillColor: Colors.white24,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          TextField(
                            controller: _passwordController,
                            obscureText: true,
                            decoration: InputDecoration(
                              labelText: 'Nueva Contraseña',
                              prefixIcon: const Icon(
                                Icons.lock,
                                color: Colors.white,
                              ),
                              filled: true,
                              fillColor: Colors.white24,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          ElevatedButton(
                            onPressed: _updateUserData,
                            child: const Text('Actualizar Datos'),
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
