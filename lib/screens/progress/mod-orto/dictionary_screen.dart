import 'dart:convert';
import 'package:lottie/lottie.dart';
import 'package:flutter/material.dart';
import 'package:uapa_app/firebase/services/openai/api_openai.dart';

class DiccionarioApp extends StatelessWidget {
  const DiccionarioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: DiccionarioScreen(),
    );
  }
}

class DiccionarioScreen extends StatefulWidget {
  const DiccionarioScreen({super.key});

  @override
  _DiccionarioScreenState createState() => _DiccionarioScreenState();
}

class _DiccionarioScreenState extends State<DiccionarioScreen> {
  final TextEditingController _controller = TextEditingController();
  Map<String, dynamic> searchWord = {};
  List<dynamic> examples = [];
  bool isLoading = false;

  String decodeText(String text) {
    return utf8.decode(text.runes.toList());
  }

  getMeaningWord() async {
    String wordSearched = _controller.text.trim();

    if (wordSearched.isEmpty) {
      setState(() {
        searchWord = {}; // Limpia los resultados anteriores
        examples = [];
      });

      // Muestra un mensaje si el campo está vacío
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Por favor, ingresa una palabra antes de buscar.',
            style: TextStyle(fontSize: 16, color: Colors.white),
          ),
          backgroundColor: Colors.redAccent,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
      searchWord = {};
    });

    String result = await assistentIA('/dictionary', wordSearched, []);
    result = decodeText(
      result.replaceAll('```json', '').replaceAll('```', '').trim(),
    );

    await Future.delayed(const Duration(seconds: 2)); // Simulación de carga

    setState(() {
      searchWord = jsonDecode(result);

      // Verifica que 'examples' sea una lista antes de asignarla
      examples = (searchWord['examples'] is List) ? searchWord['examples'] : [];

      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, size: 28, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Diccionario',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF0E3A5B),
      ),
      backgroundColor: const Color(0xFF082F49),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildSearchBar(),
            const SizedBox(height: 25),
            if (isLoading) _buildLoaderAnimation(),
            if (!isLoading) _buildSearchResults(),
          ],
        ),
      ),
    );
  }

  /// 🔹 Barra de búsqueda estilizada
  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _controller,
        decoration: InputDecoration(
          hintText: 'Buscar palabra...',
          hintStyle: const TextStyle(color: Color.fromARGB(255, 26, 24, 24)),
          border: InputBorder.none,
          suffixIcon: IconButton(
            icon: const Icon(
              Icons.search,
              color: Color.fromARGB(255, 163, 117, 0),
            ),
            onPressed: getMeaningWord,
          ),
        ),
      ),
    );
  }

  /// 🔹 Loader animado con Lottie (Centrado en el medio de la pantalla)
  Widget _buildLoaderAnimation() {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // Centra verticalmente
          children: [
            Lottie.asset(
              'assets/animations/loading.json', // Ruta de tu animación Lottie
              width: 120,
              height: 120,
            ),
            const SizedBox(height: 15),
            const Text(
              "Buscando...",
              style: TextStyle(
                color: Color.fromARGB(255, 255, 255, 255),
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 🔹 Contenido mostrado tras la búsqueda
  Widget _buildSearchResults() {
    return Expanded(
      child:
          searchWord.isNotEmpty
              ? SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildResultCard(
                      icon: Icons.text_fields,
                      title: "Palabra",
                      content: searchWord['word'] ?? '',
                    ),
                    _buildResultCard(
                      icon: Icons.menu_book,
                      title: "Definición",
                      content: searchWord['definition'] ?? '',
                    ),
                    _buildResultCard(
                      icon: Icons.category,
                      title: "Categoría gramatical",
                      content: searchWord['category'] ?? '',
                    ),
                    _buildResultCard(
                      icon: Icons.sync,
                      title: "Sinónimos",
                      content: searchWord['synonym'] ?? '',
                    ),
                    const SizedBox(height: 20),
                    if (examples.isNotEmpty) _buildExamplesCard(),
                  ],
                ),
              )
              : _buildInitialState(),
    );
  }

  /// 🔹 Tarjeta de resultados estilizada
  Widget _buildResultCard({
    required IconData icon,
    required String title,
    required String content,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 47, 73, 160).withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFE0A307), size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color.fromARGB(255, 255, 255, 255),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 Tarjeta de ejemplos estilizada
  Widget _buildExamplesCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 47, 73, 160).withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Ejemplos:",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          ...examples.map((item) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Text(
                "• $item",
                style: const TextStyle(
                  fontSize: 18,
                  color: Color.fromARGB(255, 255, 255, 255),
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  /// 🔹 Estado inicial con imagen y mensaje de bienvenida
  Widget _buildInitialState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset('assets/images/dictionary.png', width: 280),
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 25),
            child: Text(
              "¿Tienes alguna duda? Busca el significado de una palabra aquí.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }
}
