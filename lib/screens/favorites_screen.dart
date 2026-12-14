
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorite_provider.dart';
import 'pokemon_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text('Pokémon Favorit'),
        backgroundColor: const Color(0xFFDC3545),
        foregroundColor: Colors.white,
      ),
      body: Consumer<FavoriteProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.favorites.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 70,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Belum ada Pokémon favorit',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: provider.favorites.length,
            itemBuilder: (context, index) {
              final pokemon = provider.favorites[index];

              return Card(
                color: Colors.white,
                child: ListTile(
                  leading: Image.network(
                    pokemon.imageUrl,
                    width: 65,
                    height: 65,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.image_not_supported);
                    },
                  ),
                  title: Text(
                    pokemon.name.toUpperCase(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '#${pokemon.id.toString().padLeft(3, '0')}',
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PokemonDetailScreen(
                          pokemonId: pokemon.id,
                          pokemonName: pokemon.name,
                          imageUrl: pokemon.imageUrl,
                        ),
                      ),
                    );
                  },
                  
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    tooltip: 'Hapus dari favorit',
                    onPressed: () async {
                      try {
                        await context
                            .read<FavoriteProvider>()
                            .removeFavorite(pokemon.id);
                      } catch (e) {
                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Gagal menghapus favorit: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                  ),

                ),
              );
            },
          );
        },
      ),
    );
  }
}
