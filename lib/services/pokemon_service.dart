
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pokemon.dart';

class PokemonService {
  static const String baseUrl =
      'https://pokeapi.co/api/v2/pokemon';

  Future<List<Pokemon>> fetchPokemons({
    int limit = 20,
    int offset = 0,
  }) async {
    final uri = Uri.parse(baseUrl).replace(
      queryParameters: {
        'limit': limit.toString(),
        'offset': offset.toString(),
      },
    );

    try {
      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data =
            jsonDecode(response.body);

        final List results = data['results'];

        return results
            .map((item) => Pokemon.fromJson(item))
            .toList();
      } else {
        throw Exception(
          'Gagal mengambil data. Status: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Terjadi kesalahan: $e');
    }
  }
}
