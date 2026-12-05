/// Une collection privée de favoris (clés « offer:123 » / « post:45 »),
/// la plus ancienne entrée d'abord.
class FavoriteCollection {
  const FavoriteCollection({
    required this.id,
    required this.name,
    this.keys = const [],
  });

  final String id;
  final String name;
  final List<String> keys;

  FavoriteCollection copyWith({String? name, List<String>? keys}) =>
      FavoriteCollection(
        id: id,
        name: name ?? this.name,
        keys: keys ?? this.keys,
      );

  /// Depuis CollectionResponse (les éléments se chargent à part).
  factory FavoriteCollection.fromServer(Map<String, dynamic> j) =>
      FavoriteCollection(id: j['id'] as String, name: j['name'] as String);
}
