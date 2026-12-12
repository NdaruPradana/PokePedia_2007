
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/favorite_pokemon.dart';
import '../models/pokemon_detail.dart';

class FavoriteProvider extends ChangeNotifier {
  final DatabaseHelper _database = DatabaseHelper.instance;

  List<FavoritePokemon> _favorites = [];
  bool _isLoading = false;

  List<FavoritePokemon> get favorites => _favorites;
  bool get isLoading => _isLoading;

  bool isFavorite(int id) {
    return _favorites.any((pokemon) => pokemon.id == id);
  }

  Future<void> loadFavorites() async {
    _isLoading = true;
    notifyListeners();

    try {
      _favorites = await _database.getFavorites();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addFavorite(PokemonDetail pokemon) async {
    final favorite = FavoritePokemon(
      id: pokemon.id,
      name: pokemon.name,
      imageUrl: pokemon.imageUrl,
    );

    await _database.insertFavorite(favorite);
    await loadFavorites();
  }

  Future<void> removeFavorite(int id) async {
    await _database.deleteFavorite(id);
    await loadFavorites();
  }
}
