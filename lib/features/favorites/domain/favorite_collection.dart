/// Une collection privée de favoris (clés « offer:123 » / « post:45 »).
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

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'keys': keys};

  factory FavoriteCollection.fromJson(Map<String, dynamic> j) =>
      FavoriteCollection(
        id: j['id'] as String,
        name: j['name'] as String,
        keys: [for (final k in (j['keys'] as List? ?? const [])) k as String],
      );
}
