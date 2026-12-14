
import 'package:flutter_test/flutter_test.dart';
import 'package:pokepedia_2007/models/pokemon.dart';

void main() {
  group('Pokemon Model Test', () {
    test('Berhasil mengubah JSON menjadi objek Pokemon', () {
      final json = {
        'name': 'pikachu',
        'url': 'https://pokeapi.co/api/v2/pokemon/25/',
      };

      final pokemon = Pokemon.fromJson(json);

      expect(pokemon.id, 25);
      expect(pokemon.name, 'pikachu');
      expect(
        pokemon.apiUrl,
        'https://pokeapi.co/api/v2/pokemon/25/',
      );
      expect(
        pokemon.imageUrl,
        'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/25.png',
      );
    });

    test('ID Pokémon diambil dari URL dengan benar', () {
      final json = {
        'name': 'bulbasaur',
        'url': 'https://pokeapi.co/api/v2/pokemon/1/',
      };

      final pokemon = Pokemon.fromJson(json);

      expect(pokemon.id, 1);
      expect(pokemon.name, 'bulbasaur');
    });
  });
}
