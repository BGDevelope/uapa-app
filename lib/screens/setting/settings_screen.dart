import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:uapa_app/firebase/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supabase;

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final AuthService _authService = AuthService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  XFile? _profileImage;
  String? _profileImageUrl;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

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

  bool _isPickingImage =
      false; // Add this at the class level with other variables
  Future<void> _pickImage() async {
    if (_isPickingImage) return;

    setState(() => _isPickingImage = true);

    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 70,
      );

      if (image != null && mounted) {
        final file = File(image.path);
        final sizeInBytes = await file.length();
        final sizeInMb = sizeInBytes / (1024 * 1024);

        if (sizeInMb > 2) {
          throw Exception(
            'La imagen es demasiado grande. Máximo 2MB permitido.',
          );
        }

        setState(() => _profileImage = image);
      }
    } on supabase.StorageException catch (e) {
      if (mounted) {
        AwesomeDialog(
          context: context,
          dialogType: DialogType.error,
          title: 'Error de Supabase',
          desc: 'No se pudo subir la imagen: ${e.message}',
        ).show();
      }
    } catch (e) {
      if (mounted) {
        AwesomeDialog(
          context: context,
          dialogType: DialogType.error,
          title: 'Error',
          desc: e.toString(),
        ).show();
      }
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  Future<void> _updateUserData() async {
    setState(() => _isLoading = true);

    try {
      String name = _nameController.text.trim();
      if (name.isEmpty) {
        throw Exception('El nombre no puede estar vacío');
      }

      String? imageUrl = _profileImageUrl;
      if (_profileImage != null) {
        File imageFile = File(_profileImage!.path);
        imageUrl = await _authService.uploadProfileImage(imageFile);

        if (imageUrl == null) {
          throw Exception(
            'No se pudo subir la imagen. Por favor, intenta con otra imagen o más tarde.',
          );
        }

        setState(() {
          _profileImageUrl = imageUrl;
          _profileImage = null;
        });
      }

      await _authService.updateUserProfile(name: name, imageUrl: imageUrl);

      if (mounted) {
        AwesomeDialog(
          context: context,
          dialogType: DialogType.success,
          animType: AnimType.bottomSlide,
          title: 'Éxito',
          desc: 'Perfil actualizado correctamente',
          btnOkColor: Colors.green,
          btnOkOnPress: () {
            _loadUserData(); // Reload user data
            Navigator.pushReplacementNamed(context, '/home');
          },
        ).show();
      }
    } catch (e) {
      if (mounted) {
        AwesomeDialog(
          context: context,
          dialogType: DialogType.error,
          animType: AnimType.bottomSlide,
          title: 'Error',
          desc: e.toString(),
          btnOkColor: Colors.red,
          btnOkOnPress: () {},
        ).show();
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _changePassword() async {
    String currentPassword = _currentPasswordController.text.trim();
    String newPassword = _newPasswordController.text.trim();

    // Validate empty fields
    if (currentPassword.isEmpty || newPassword.isEmpty) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        animType: AnimType.bottomSlide,
        title: 'Error',
        desc: 'Todos los campos son obligatorios',
        btnOkColor: Colors.red,
        btnOkOnPress: () {},
      ).show();
      return;
    }

    // Validate new password length
    if (newPassword.length < 6) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        animType: AnimType.bottomSlide,
        title: 'Error',
        desc: 'La nueva contraseña debe tener al menos 6 caracteres',
        btnOkColor: Colors.red,
        btnOkOnPress: () {},
      ).show();
      return;
    }

    setState(() => _isLoading = true);

    String? error = await _authService.verifyAndChangePassword(
      currentPassword,
      newPassword,
    );

    setState(() => _isLoading = false);

    if (error != null) {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.error,
        animType: AnimType.bottomSlide,
        title: 'Error',
        desc:
            error.contains('wrong-password')
                ? 'La contraseña actual es incorrecta'
                : error,
        btnOkColor: Colors.red,
        btnOkOnPress: () {},
      ).show();
    } else {
      AwesomeDialog(
        context: context,
        dialogType: DialogType.success,
        animType: AnimType.bottomSlide,
        title: 'Éxito',
        desc: 'Contraseña actualizada correctamente',
        btnOkColor: Colors.green,
        btnOkOnPress: () {
          _currentPasswordController.clear();
          _newPasswordController.clear();
        },
      ).show();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    const Color darkBackground = Color(0xFF022B3A);
    const Color accentColor = Color(0xFFE0A307);

    return Scaffold(
      backgroundColor: darkBackground,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: const Text(
          'Mi Perfil',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 24,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [darkBackground, const Color(0xFF063B54)],
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Container(
                        height: size.height * 0.30, // Reduced from 0.35 to 0.30
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFE0A307), Color(0xFFFFC107)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(50),
                            bottomRight: Radius.circular(50),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned(
                              bottom: 20, // Reduced from 30 to 20
                              child: Column(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.3),
                                          blurRadius: 15,
                                          offset: const Offset(0, 5),
                                        ),
                                      ],
                                    ),
                                    child: GestureDetector(
                                      onTap: _pickImage,
                                      child: CircleAvatar(
                                        radius: 45,
                                        backgroundColor: Colors.white,
                                        child: CircleAvatar(
                                          radius: 43,
                                          backgroundColor: Colors.grey[300],
                                          backgroundImage:
                                              _profileImage != null
                                                  ? FileImage(
                                                    File(_profileImage!.path),
                                                  )
                                                  : _profileImageUrl != null
                                                  ? NetworkImage(
                                                    _profileImageUrl!,
                                                  )
                                                  : null,
                                          child:
                                              _profileImage == null &&
                                                      _profileImageUrl == null
                                                  ? const Icon(
                                                    Icons.camera_alt,
                                                    size: 35,
                                                    color: Colors.white70,
                                                  )
                                                  : null,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (_profileImage != null) ...[
                                    const SizedBox(height: 10),
                                    ElevatedButton.icon(
                                      onPressed: _updateUserData,
                                      icon: const Icon(
                                        Icons.cloud_upload,
                                        size: 18,
                                      ),
                                      label: const Text('Actualizar Foto'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: const Color(
                                          0xFFE0A307,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 8,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 10),
                                  Text(
                                    _nameController.text,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black26,
                                          offset: Offset(0, 2),
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            _buildSettingsCard("Información Personal", [
                              _buildTextField(
                                controller: _nameController,
                                label: 'Nombre Completo',
                                icon: Icons.person_outline,
                              ),
                              const SizedBox(height: 20),
                              _buildButton(
                                'Actualizar Información',
                                _updateUserData,
                                icon: Icons.save_outlined,
                              ),
                            ]),
                            const SizedBox(height: 20),
                            _buildSettingsCard("Seguridad", [
                              _buildTextField(
                                controller: _currentPasswordController,
                                label: 'Contraseña Actual',
                                icon: Icons.lock_outline,
                                isPassword: true,
                              ),
                              const SizedBox(height: 16),
                              _buildTextField(
                                controller: _newPasswordController,
                                label: 'Nueva Contraseña',
                                icon: Icons.lock_open_outlined,
                                isPassword: true,
                              ),
                              const SizedBox(height: 20),
                              _buildButton(
                                'Cambiar Contraseña',
                                _changePassword,
                                icon: Icons.security,
                              ),
                            ]),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildSettingsCard(String title, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
        prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.7)),
        filled: true,
        fillColor: Colors.white.withOpacity(0.08),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE0A307), width: 2),
        ),
      ),
    );
  }

  Widget _buildButton(String text, VoidCallback onPressed, {IconData? icon}) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE0A307),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 20,
                color: Colors.white,
              ), // Added color: Colors.white
              const SizedBox(width: 8),
            ],
            Text(
              text,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white, // Added color: Colors.white
              ),
            ),
          ],
        ),
      ),
    );
  }
}
