
import 'package:flutter/material.dart';

import '../models/pokemon_detail.dart';
import '../services/pokemon_service.dart';
import 'package:provider/provider.dart';
import '../providers/favorite_provider.dart';

class PokemonDetailScreen extends StatefulWidget {
  final int pokemonId;
  final String pokemonName;
  final String imageUrl;

  const PokemonDetailScreen({
    super.key,
    required this.pokemonId,
    required this.pokemonName,
    required this.imageUrl,
  });

  @override
  State<PokemonDetailScreen> createState() =>
      _PokemonDetailScreenState();
}

class _PokemonDetailScreenState
    extends State<PokemonDetailScreen> {
  final PokemonService _service = PokemonService();

  late Future<PokemonDetail> _detailFuture;

  @override
  void initState() {
    super.initState();
    _detailFuture =
        _service.fetchPokemonDetail(widget.pokemonId);
  }

  void retry() {
    setState(() {
      _detailFuture =
          _service.fetchPokemonDetail(widget.pokemonId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        title: Text(widget.pokemonName.toUpperCase()),
        actions: [
          
          Consumer<FavoriteProvider>(
            builder: (context, provider, child) {
              final isSaved = provider.isFavorite(widget.pokemonId);

              return IconButton(
                icon: Icon(
                  isSaved ? Icons.favorite : Icons.favorite_border,
                  color: isSaved ? Colors.white : Colors.white,
                ),
                tooltip: isSaved ? 'Hapus favorit' : 'Tambah favorit',
                onPressed: () async {
                  try {
                    if (provider.isFavorite(widget.pokemonId)) {
                      await provider.removeFavorite(widget.pokemonId);
                    } else {
                      final detail = await _detailFuture;

                      if (!context.mounted) return;

                      await provider.addFavorite(detail);
                    }

                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          provider.isFavorite(widget.pokemonId)
                              ? 'Berhasil ditambahkan ke favorit'
                              : 'Berhasil dihapus dari favorit',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  } catch (e) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Gagal memperbarui favorit: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
              );
            },
          ),

        ],
      ),

      body: FutureBuilder<PokemonDetail>(
        future: _detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.wifi_off,
                    size: 55,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 12),
                  const Text('Gagal memuat detail Pokémon'),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: retry,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: Text('Data Pokémon tidak tersedia'),
            );
          }

          final pokemon = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const SizedBox(height: 10),

                Hero(
                  tag: 'pokemon-${pokemon.id}',
                  child: Image.network(
                    pokemon.imageUrl.isNotEmpty
                        ? pokemon.imageUrl
                        : widget.imageUrl,
                    height: 220,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.image_not_supported,
                        size: 100,
                      );
                    },
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  '#${pokemon.id.toString().padLeft(3, '0')}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 18,
                  ),
                ),

                Text(
                  pokemon.name.toUpperCase(),
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),

                const SizedBox(height: 16),

                Wrap(
                  spacing: 10,
                  children: pokemon.types.map((type) {
                    return Chip(
                      label: Text(
                        type.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      backgroundColor: typeColor(type),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: infoCard(
                        'TINGGI',
                        '${pokemon.height / 10} m',
                        Icons.height,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: infoCard(
                        'BERAT',
                        '${pokemon.weight / 10} kg',
                        Icons.monitor_weight_outlined,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Base Stats',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                ...pokemon.stats.entries.map((entry) {
                  return statBar(
                    entry.key,
                    entry.value,
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget infoCard(String title, String value, IconData icon) {
    return Card(
      color: Theme.of(context).cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFFDC3545)),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget statBar(String name, int value) {
    final label = name
        .replaceAll('-', ' ')
        .split(' ')
        .map((word) =>
            word[0].toUpperCase() + word.substring(1))
        .join(' ');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label),
              Text(
                value.toString(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          LinearProgressIndicator(
            value: (value / 255).clamp(0.0, 1.0),
            minHeight: 8,
            borderRadius: BorderRadius.circular(10),
            backgroundColor: Colors.grey.shade300,
            color: const Color(0xFFDC3545),
          ),
        ],
      ),
    );
  }

  Color typeColor(String type) {
    const colors = {
      'fire': Color(0xFFEE8130),
      'water': Color(0xFF6390F0),
      'grass': Color(0xFF7AC74C),
      'electric': Color(0xFFF7D02C),
      'psychic': Color(0xFFF95587),
      'ice': Color(0xFF96D9D6),
      'dragon': Color(0xFF6F35FC),
      'dark': Color(0xFF705746),
      'fairy': Color(0xFFD685AD),
      'fighting': Color(0xFFC22E28),
      'poison': Color(0xFFA33EA1),
      'ground': Color(0xFFE2BF65),
      'flying': Color(0xFFA98FF3),
      'bug': Color(0xFFA6B91A),
      'rock': Color(0xFFB6A136),
      'ghost': Color(0xFF735797),
      'steel': Color(0xFFB7B7CE),
      'normal': Color(0xFFA8A77A),
    };

    return colors[type] ?? Colors.grey;
  }
}
