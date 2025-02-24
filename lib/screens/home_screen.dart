import 'dart:io';
import 'package:flutter/material.dart';
import 'package:uapa_app/screens/ranking_screen.dart';
import 'package:uapa_app/screens/archive/database.dart';
import 'package:uapa_app/screens/setting/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _userName = "Usuario";
  String? _avatarPath;

  final List<Widget> _screens = <Widget>[
    const Center(
      child: Text(
        '¡Bienvenido a la app!',
        style: TextStyle(fontSize: 24, color: Colors.white),
      ),
    ),
    const RankingScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final user = await getLoggedInUser();
    if (user != null) {
      setState(() {
        _userName = user['name'] ?? "Usuario";
        // Aquí guardamos la ruta local de la imagen
        if (user['avatarUrl'] != null &&
            user['avatarUrl'].toString().isNotEmpty) {
          _avatarPath = user['avatarUrl'];
        } else {
          _avatarPath = null;
        }
      });
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      // Si regresas a la pestaña 0 (Inicio), recargas la data
      if (index == 0) {
        _loadUserData();
      }
    });
  }

  // Header con la foto y el nombre
  Widget _buildHeader() {
    return Container(
      color: const Color(0xFF063B54),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Foto
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white.withOpacity(0.2),
            backgroundImage:
                (_avatarPath != null && _avatarPath!.isNotEmpty)
                    ? FileImage(File(_avatarPath!)) // FileImage para ruta local
                    : null,
            child:
                (_avatarPath == null || _avatarPath!.isEmpty)
                    ? const Icon(Icons.person, color: Colors.white)
                    : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _userName,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Ícono de ajustes en la parte superior derecha
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () async {
              // Navegamos a SettingsScreen y esperamos el resultado
              final updated = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
              // Si se actualizaron los datos, recargamos la info
              if (updated == true) {
                _loadUserData();
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Container(
        color: const Color(0xFF063B54),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(child: _screens[_selectedIndex]),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        backgroundColor: const Color(0xFF063B54),
        selectedItemColor: Colors.amberAccent,
        unselectedItemColor: Colors.white70,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(
            icon: Icon(Icons.leaderboard),
            label: 'Ranking',
          ),
        ],
      ),
    );
  }
}
