import 'dart:async';

import 'package:flutter/material.dart';

import '../models/pokemon.dart';
import '../services/pokemon_service.dart';

class PokemonProvider extends ChangeNotifier {
  final PokemonService _service = PokemonService();

  static const int _pageSize = 20;
  static const Duration _debounceDuration = Duration(milliseconds: 400);

  static const List<String> availableTypes = [
    'normal',
    'fire',
    'water',
    'electric',
    'grass',
    'ice',
    'fighting',
    'poison',
    'ground',
    'flying',
    'psychic',
    'bug',
    'rock',
    'ghost',
    'dragon',
    'dark',
    'steel',
    'fairy',
  ];

  List<Pokemon> _pokemons = [];

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;

  String? _errorMessage;
  String? _loadMoreError;

  String _searchQuery = '';
  String _pendingSearchQuery = '';

  String? _selectedType;

  int _offset = 0;
  int _typeRequestId = 0;

  Timer? _searchDebounce;
  Timer? _typeDebounce;

  List<Pokemon> get pokemons {
    if (_searchQuery.isEmpty) {
      return _pokemons;
    }

    return _pokemons.where((pokemon) {
      return pokemon.name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;

  String? get errorMessage => _errorMessage;
  String? get loadMoreError => _loadMoreError;

  String? get selectedType => _selectedType;

  // Pencarian dengan debounce.
  void searchPokemon(String query) {
    _pendingSearchQuery = query;

    _searchDebounce?.cancel();

    _searchDebounce = Timer(_debounceDuration, () {
      _searchQuery = _pendingSearchQuery;
      notifyListeners();
    });
  }

  // Filter tipe dengan debounce.
  void setType(String? type) {
    if (_selectedType == type) return;

    _selectedType = type;

    _typeDebounce?.cancel();

    // Batalkan request tipe sebelumnya.
    _typeRequestId++;

    _typeDebounce = Timer(_debounceDuration, () {
      if (type == null) {
        fetchPokemons();
      } else {
        _fetchPokemonsByType(type);
      }
    });

    notifyListeners();
  }

  Future<void> fetchPokemons() async {
    _typeDebounce?.cancel();

    final requestId = ++_typeRequestId;

    _isLoading = true;
    _isLoadingMore = false;
    _hasMore = true;

    _errorMessage = null;
    _loadMoreError = null;

    _offset = 0;
    _pokemons = [];

    notifyListeners();

    try {
      final results = await _service.fetchPokemons(limit: _pageSize, offset: 0);

      if (requestId != _typeRequestId) return;

      _pokemons = results;
      _offset = results.length;
      _hasMore = results.length == _pageSize;
    } catch (e) {
      if (requestId == _typeRequestId) {
        _errorMessage = e.toString();
      }
    } finally {
      if (requestId == _typeRequestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> _fetchPokemonsByType(String type) async {
    final requestId = ++_typeRequestId;

    _isLoading = true;
    _isLoadingMore = false;
    _hasMore = false;

    _errorMessage = null;
    _loadMoreError = null;

    _pokemons = [];

    notifyListeners();

    try {
      final results = await _service.fetchPokemonsByType(type);

      if (requestId != _typeRequestId) return;

      _pokemons = results;
    } catch (e) {
      if (requestId == _typeRequestId) {
        _errorMessage = e.toString();
      }
    } finally {
      if (requestId == _typeRequestId) {
        _isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> refreshPokemons() async {
    final currentType = _selectedType;

    _typeDebounce?.cancel();

    if (currentType == null) {
      await fetchPokemons();
    } else {
      await _fetchPokemonsByType(currentType);
    }
  }

  Future<void> loadMorePokemons() async {
    if (_selectedType != null ||
        _isLoading ||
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

      final existingIds = _pokemons.map((pokemon) => pokemon.id).toSet();

      final newPokemons = results.where((pokemon) {
        return !existingIds.contains(pokemon.id);
      }).toList();

      _pokemons.addAll(newPokemons);
      _offset += results.length;

      if (results.length < _pageSize ||
          results.isEmpty ||
          newPokemons.isEmpty) {
        _hasMore = false;
      }
    } catch (e) {
      _loadMoreError = e.toString();
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _typeDebounce?.cancel();
    _service.dispose();

    super.dispose();
  }
}
