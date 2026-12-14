
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pokepedia_2007/models/pokemon.dart';
import 'package:pokepedia_2007/screens/home_screen.dart';

void main() {
  testWidgets('PokemonCard menampilkan ID dan nama Pokémon',
      (WidgetTester tester) async {
    final pokemon = Pokemon(
      id: 25,
      name: 'pikachu',
      imageUrl: 'https://example.com/pikachu.png',
      apiUrl: 'https://pokeapi.co/api/v2/pokemon/25/',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PokemonCard(pokemon: pokemon),
        ),
      ),
    );

    expect(find.text('#025'), findsOneWidget);
    expect(find.text('PIKACHU'), findsOneWidget);
    expect(find.byType(PokemonCard), findsOneWidget);
    expect(find.byType(Hero), findsOneWidget);
  });
}
