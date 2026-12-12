
import 'package:flutter/material.dart';
import '../models/pokemon.dart';
import '../services/pokemon_service.dart';

class PokemonProvider extends ChangeNotifier {
  final PokemonService _service = PokemonService();

  List<Pokemon> _pokemons = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  List<Pokemon> get pokemons {
    if (_searchQuery.isEmpty) return _pokemons;

    return _pokemons.where((pokemon) {
      return pokemon.name
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
    }).toList();
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchPokemons() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _pokemons = await _service.fetchPokemons(
        limit: 20,
        offset: 0,
      );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void searchPokemon(String query) {
    _searchQuery = query;
    notifyListeners();
  }
}
