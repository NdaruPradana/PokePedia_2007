
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/favorite_pokemon.dart';
import '../models/pokemon_detail.dart';

class FavoriteProvider extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;

  List<FavoritePokemon> _favorites = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<FavoritePokemon> get favorites =>
      List.unmodifiable(_favorites);

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool isFavorite(int id) {
    return _favorites.any((pokemon) => pokemon.id == id);
  }

  Future<void> loadFavorites() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _database.getFavorites();
      _favorites = data;
    } catch (e) {
      _errorMessage = 'Gagal memuat favorit: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Menambahkan favorit dengan pembaruan UI langsung.
  Future<void> addFavorite(PokemonDetail pokemon) async {
    if (isFavorite(pokemon.id)) return;

    final favorite = FavoritePokemon(
      id: pokemon.id,
      name: pokemon.name,
      imageUrl: pokemon.imageUrl,
    );

    // Simpan kondisi sebelumnya untuk rollback.
    _favorites = [..._favorites, favorite];
    notifyListeners();

    try {
      await _database.insertFavorite(favorite);
      _errorMessage = null;
    } catch (e) {
      _favorites = _favorites
          .where((item) => item.id != pokemon.id)
          .toList();

      _errorMessage = 'Gagal menyimpan favorit: $e';
      notifyListeners();
      rethrow;
    }
  }

  // Menghapus favorit dengan pembaruan UI langsung.
  Future<void> removeFavorite(int id) async {
    final index = _favorites.indexWhere(
      (pokemon) => pokemon.id == id,
    );

    if (index == -1) return;

    final removedPokemon = _favorites[index];

    _favorites = [..._favorites]
      ..removeAt(index);

    notifyListeners();

    try {
      await _database.deleteFavorite(id);
      _errorMessage = null;
    } catch (e) {
      _favorites = [..._favorites]
        ..insert(index, removedPokemon);

      _errorMessage = 'Gagal menghapus favorit: $e';
      notifyListeners();
      rethrow;
    }
  }
}
