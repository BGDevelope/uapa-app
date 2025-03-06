import 'package:flutter/material.dart';
import 'package:uapa_app/firebase/services/auth_service.dart';
import 'package:uapa_app/screens/ranking_screen.dart';
import 'package:uapa_app/screens/setting/settings_screen.dart';
import 'package:uapa_app/screens/progress/progress_screen.dart';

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
    const ProgressScreen(),
    const RankingScreen(),
    // Si quisieras tener una pantalla para "Salir", podrías ponerla aquí,
    // pero normalmente para logout no necesitas otra pantalla, solo la acción.
  ];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final authService = AuthService();
    final userData = await authService.getUserData();

    if (userData != null) {
      setState(() {
        _userName = userData['name'] ?? "Usuario";
        _avatarPath = userData['avatarUrl'] ?? null;
      });
    }
  }

  void _onItemTapped(int index) {
    if (index == 2) {
      // Aquí colocas tu lógica de logout.
      // Ejemplo: limpiar la sesión y navegar a la pantalla de login.
      Navigator.pushReplacementNamed(context, '/login');
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  Widget _buildHeader() {
    return Container(
      color: const Color(0xFF063B54),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white.withOpacity(0.2),
            backgroundImage:
                (_avatarPath != null && _avatarPath!.isNotEmpty)
                    ? NetworkImage(_avatarPath!) as ImageProvider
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
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () async {
              final updated = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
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
          BottomNavigationBarItem(
            icon: Icon(Icons.exit_to_app),
            label: 'Salir',
          ),
        ],
      ),
    );
  }
}
