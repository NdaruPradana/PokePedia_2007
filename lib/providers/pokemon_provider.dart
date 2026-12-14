
import 'package:flutter/material.dart';

import '../models/pokemon.dart';
import '../services/pokemon_service.dart';

class PokemonProvider extends ChangeNotifier {
  final PokemonService _service = PokemonService();

  static const int _pageSize = 20;

  List<Pokemon> _pokemons = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;

  String? _errorMessage;
  String? _loadMoreError;
  String _searchQuery = '';

  int _offset = 0;

  List<Pokemon> get pokemons {
    if (_searchQuery.isEmpty) return _pokemons;

    return _pokemons.where((pokemon) {
      return pokemon.name
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
    }).toList();
  }

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;

  String? get errorMessage => _errorMessage;
  String? get loadMoreError => _loadMoreError;

  // Memuat ulang data dari halaman pertama.
  Future<void> fetchPokemons() async {
    if (_isLoading) return;

    _isLoading = true;
    _isLoadingMore = false;
    _hasMore = true;
    _errorMessage = null;
    _loadMoreError = null;
    _offset = 0;
    _pokemons = [];

    notifyListeners();

    try {
      final results = await _service.fetchPokemons(
        limit: _pageSize,
        offset: 0,
      );

      _pokemons = results;
      _offset = results.length;
      _hasMore = results.length == _pageSize;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mengambil halaman berikutnya ketika pengguna menggulir.
  Future<void> loadMorePokemons() async {
    if (_isLoading ||
        _isLoadingMore ||
        !_hasMore ||
        _errorMessage != null) {
      return;
    }

    _isLoadingMore = true;
    _loadMoreError = null;
    notifyListeners();

    try {
      final results = await _service.fetchPokemons(
        limit: _pageSize,
        offset: _offset,
      );

      // Mencegah data Pokémon yang sama masuk dua kali.
      final existingIds = _pokemons.map((pokemon) => pokemon.id).toSet();

      final newPokemons = results.where(
        (pokemon) => !existingIds.contains(pokemon.id),
      ).toList();

      _pokemons.addAll(newPokemons);
      _offset += results.length;

      // Jika hasil kurang dari 20, berarti halaman terakhir.
      if (results.length < _pageSize) {
        _hasMore = false;
      }

      // Menghindari pengulangan permintaan jika tidak ada data baru.
      if (results.isEmpty || newPokemons.isEmpty) {
        _hasMore = false;
      }
    } catch (e) {
      _loadMoreError = e.toString();
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  void searchPokemon(String query) {
    _searchQuery = query;
    notifyListeners();
  }
}
