
import 'package:flutter/material.dart';
import 'services/pokemon_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const ApiTestPage(),
    );
  }
}

class ApiTestPage extends StatefulWidget {
  const ApiTestPage({super.key});

  @override
  State<ApiTestPage> createState() => _ApiTestPageState();
}

class _ApiTestPageState extends State<ApiTestPage> {
  final PokemonService service = PokemonService();

  String result = 'Tekan tombol untuk mengambil data';

  Future<void> testApi() async {
    setState(() {
      result = 'Mengambil data...';
    });

    try {
      final pokemons = await service.fetchPokemons();

      if (!mounted) return;

      setState(() {
        result = pokemons
            .map((pokemon) =>
                '${pokemon.id}. ${pokemon.name}')
            .join('\n');
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        result = 'Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PokéPedia API Test'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: testApi,
              child: const Text('Ambil Data Pokémon'),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Text(result),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
