import 'package:flutter/material.dart';
import 'package:uapa_app/firebase/services/openai/api_openai.dart';
import 'dart:convert';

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
  List<dynamic> examples = ['', ''];

  String decodeText(String text) {
    return utf8.decode(text.runes.toList());
  }

  getMeaningWord() async {
    String wordSeached = _controller.text.trim();
    String result = await assistentIA('/dictionary', wordSeached);
    result = decodeText(
      result.replaceAll('```json', '').replaceAll('```', '').trim(),
    );

    setState(() {
      searchWord = jsonDecode(result);
      examples = searchWord['examples'];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Diccionario'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                labelText: '¿Qué palabra buscas?',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: getMeaningWord,
                ),
              ),
            ),
            const SizedBox(height: 35),
            if (searchWord.isNotEmpty) ...{
              Text(
                searchWord['word'] ?? ' ',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                searchWord['definition'] ?? ' ',
                style: TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Categoria gramatical: ",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    searchWord['category'] ?? ' ',
                    style: TextStyle(fontSize: 20),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Sinonimos: ",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    searchWord['synonym'] ?? ' ',
                    style: TextStyle(fontSize: 20),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              const Text(
                "Ejemplos:",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 25),
              Column(
                children:
                    examples.map<Widget>((item) {
                      return Text('-$item', style: TextStyle(fontSize: 18));
                    }).toList(),
              ),
            } else ...{
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/images/book.png'),
                  const Text(
                    "Tienes alguna duda?, busca el significado de esa palabra aquí.",
                    style: TextStyle(fontSize: 20),
                  ),
                ],
              ),
            },
          ],
        ),
      ),
    );
  }
}
