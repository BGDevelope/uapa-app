import 'package:flutter/material.dart';
import 'package:uapa_app/screens/ranking_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Índice para controlar la pantalla seleccionada.
  int _selectedIndex = 0;

  // Lista de pantallas a mostrar según la opción seleccionada.
  final List<Widget> _screens = <Widget>[
    // Pantalla de Inicio.
    const Center(
      child: Text(
        '¡Bienvenido a la app!',
        style: TextStyle(fontSize: 24, color: Colors.white),
      ),
    ),
    // Pantalla de Ranking de Tests.
    const RankingScreen(),
  ];

  // Actualiza el índice seleccionado.
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar transparente para que se note el color de fondo

      // Permite que el fondo ocupe toda la pantalla, detrás del AppBar
      extendBodyBehindAppBar: true,

      // En lugar de un gradiente, usamos un color fijo
      body: Container(
        color: const Color(0xFF063B54),
        child: SafeArea(child: _screens[_selectedIndex]),
      ),

      // Barra de navegación inferior
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        backgroundColor: const Color(0xFF063B54), // Mismo azul oscuro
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
