
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:pokepedia_2007/services/pokemon_service.dart';

void main() {
  group('PokemonService Test', () {
    test('Berhasil mengambil daftar Pokémon dari API', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v2/pokemon');
        expect(request.url.queryParameters['limit'], '20');

        return http.Response(
          jsonEncode({
            'results': [
              {
                'name': 'bulbasaur',
                'url': 'https://pokeapi.co/api/v2/pokemon/1/',
              },
              {
                'name': 'ivysaur',
                'url': 'https://pokeapi.co/api/v2/pokemon/2/',
              },
            ],
          }),
          200,
        );
      });

      final service = PokemonService(client: mockClient);

      final result = await service.fetchPokemons();

      expect(result.length, 2);
      expect(result[0].name, 'bulbasaur');
      expect(result[0].id, 1);
      expect(result[1].name, 'ivysaur');
      expect(result[1].id, 2);

      service.dispose();
    });

    test('Menangani respons API dengan status code selain 200', () async {
      final mockClient = MockClient((request) async {
        return http.Response(
          'Server Error',
          500,
        );
      });

      final service = PokemonService(client: mockClient);

      expect(
        () => service.fetchPokemons(),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('Status: 500'),
          ),
        ),
      );

      service.dispose();
    });
  });
}
