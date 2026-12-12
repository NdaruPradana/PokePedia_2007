
class PokemonDetail {
  final int id;
  final String name;
  final String imageUrl;
  final int height;
  final int weight;
  final List<String> types;
  final Map<String, int> stats;

  PokemonDetail({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.height,
    required this.weight,
    required this.types,
    required this.stats,
  });

  factory PokemonDetail.fromJson(Map<String, dynamic> json) {
    final sprites = json['sprites'];
    final officialArtwork =
        sprites['other']?['official-artwork'];

    return PokemonDetail(
      id: json['id'],
      name: json['name'],
      imageUrl: officialArtwork?['front_default'] ??
          sprites['front_default'] ??
          '',
      height: json['height'],
      weight: json['weight'],
      types: (json['types'] as List)
          .map((item) => item['type']['name'] as String)
          .toList(),
      stats: {
        for (final item in json['stats'])
          item['stat']['name'] as String:
              item['base_stat'] as int,
      },
    );
  }
}
