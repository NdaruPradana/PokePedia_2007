import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/pokemon.dart';
import '../models/pokemon_detail.dart';

class PokemonService {
  static const String baseUrl = 'https://pokeapi.co/api/v2/pokemon';

  final http.Client _client;

  PokemonService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Pokemon>> fetchPokemons({int limit = 20, int offset = 0}) async {
    final uri = Uri.parse(baseUrl).replace(
      queryParameters: {'limit': limit.toString(), 'offset': offset.toString()},
    );

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        final List results = data['results'];

        return results.map((item) {
          return Pokemon.fromJson(item as Map<String, dynamic>);
        }).toList();
      }

      throw Exception('Gagal mengambil data. Status: ${response.statusCode}');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  Future<List<Pokemon>> fetchPokemonsByType(String type) async {
    final uri = Uri.parse('https://pokeapi.co/api/v2/type/$type');

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        final List results = data['pokemon'];

        return results.map((item) {
          final pokemonData = item['pokemon'] as Map<String, dynamic>;

          return Pokemon.fromJson(pokemonData);
        }).toList();
      }

      throw Exception(
        'Gagal mengambil Pokémon tipe $type. '
        'Status: ${response.statusCode}',
      );
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  Future<PokemonDetail> fetchPokemonDetail(int id) async {
    final uri = Uri.parse('$baseUrl/$id');

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        return PokemonDetail.fromJson(data);
      }

      throw Exception('Gagal mengambil data. Status: ${response.statusCode}');
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }

  void dispose() {
    _client.close();
  }
}
