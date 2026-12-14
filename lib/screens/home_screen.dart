import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/pokemon_provider.dart';
import '../models/pokemon.dart';
import 'pokemon_detail_screen.dart';
import 'settings_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<PokemonProvider>().fetchPokemons();
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 300) {
      context.read<PokemonProvider>().loadMorePokemons();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        title: Text(
          _selectedIndex == 0 ? 'PokéPedia' : 'Pokémon Favorit',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (_selectedIndex == 0)
            IconButton(
              icon: const Icon(Icons.settings),
              tooltip: 'Pengaturan',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
            ),
        ],
      ),
      body: _selectedIndex == 0 ? _buildHomeContent() : const FavoritesScreen(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorite',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            onChanged: (value) {
              context.read<PokemonProvider>().searchPokemon(value);
            },
            decoration: InputDecoration(
              hintText: 'Cari Pokémon...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Theme.of(context).cardColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),

        // Dropdown filter tipe Pokémon.
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Consumer<PokemonProvider>(
            builder: (context, provider, child) {
              return DropdownButtonFormField<String>(
                value: provider.selectedType ?? 'all',
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: 'Filter berdasarkan tipe elemen',
                  prefixIcon: const Icon(Icons.filter_list),
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: [
                  const DropdownMenuItem(
                    value: 'all',
                    child: Text('Semua Tipe'),
                  ),
                  ...PokemonProvider.availableTypes.map((type) {
                    return DropdownMenuItem(
                      value: type,
                      child: Text(type[0].toUpperCase() + type.substring(1)),
                    );
                  }),
                ],
                onChanged: (value) {
                  provider.setType(value == 'all' ? null : value);
                },
              );
            },
          ),
        ),

        // Daftar Pokémon.
        Expanded(
          child: Consumer<PokemonProvider>(
            builder: (context, provider, child) {
              if (provider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (provider.errorMessage != null) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.wifi_off, size: 55, color: Colors.grey),
                      const SizedBox(height: 12),
                      const Text('Gagal memuat Pokémon'),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: provider.refreshPokemons,
                        child: const Text('Coba Lagi'),
                      ),
                    ],
                  ),
                );
              }

              if (provider.pokemons.isEmpty) {
                return RefreshIndicator(
                  onRefresh: provider.refreshPokemons,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: 250,
                        child: Center(
                          child: Text(
                            'Pokémon tidak ditemukan',
                            style: TextStyle(
                              color: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.color,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: provider.refreshPokemons,
                child: GridView.builder(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.85,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount:
                      provider.pokemons.length +
                      (_showPaginationFooter(provider) ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= provider.pokemons.length) {
                      return _buildPaginationFooter(provider);
                    }

                    final pokemon = provider.pokemons[index];

                    return PokemonCard(pokemon: pokemon);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  bool _showPaginationFooter(PokemonProvider provider) {
    return provider.isLoadingMore ||
        provider.loadMoreError != null ||
        provider.hasMore;
  }

  Widget _buildPaginationFooter(PokemonProvider provider) {
    if (provider.loadMoreError != null) {
      return Center(
        child: TextButton.icon(
          onPressed: provider.loadMorePokemons,
          icon: const Icon(Icons.refresh),
          label: const Text('Gagal memuat. Coba lagi'),
        ),
      );
    }

    if (provider.isLoadingMore) {
      return const Center(child: CircularProgressIndicator());
    }

    return const Center(
      child: Text(
        'Gulir untuk memuat Pokémon lainnya',
        style: TextStyle(color: Colors.grey),
      ),
    );
  }
}

class PokemonCard extends StatelessWidget {
  final Pokemon pokemon;

  const PokemonCard({super.key, required this.pokemon});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).cardColor,
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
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
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Hero(
                tag: 'pokemon-${pokemon.id}',
                child: Image.network(
                  pokemon.imageUrl,
                  fit: BoxFit.contain,
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;

                    return const Center(child: CircularProgressIndicator());
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.image_not_supported, size: 50);
                  },
                ),
              ),
            ),
            Text(
              '#${pokemon.id.toString().padLeft(3, '0')}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              pokemon.name.toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
