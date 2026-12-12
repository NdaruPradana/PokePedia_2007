
class Pokemon {
  final int id;
  final String name;
  final String imageUrl;
  final String apiUrl;

  Pokemon({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.apiUrl,
  });

  factory Pokemon.fromJson(Map<String, dynamic> json) {
    final String url = json['url'];

    final int id = int.parse(
      Uri.parse(url).pathSegments
          .where((segment) => segment.isNotEmpty)
          .last,
    );

    return Pokemon(
      id: id,
      name: json['name'],
      apiUrl: url,
      imageUrl:
          'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/$id.png',
    );
  }
}
