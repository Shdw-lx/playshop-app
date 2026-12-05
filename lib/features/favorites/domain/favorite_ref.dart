enum FavoriteKind { offer, post }

/// Ce qu'on peut garder : une offre ou une publication.
class FavoriteRef {
  const FavoriteRef.offer(this.id) : kind = FavoriteKind.offer;
  const FavoriteRef.post(this.id) : kind = FavoriteKind.post;

  /// Retrouve l'élément depuis sa clé (« offer:123 » ou « post:45 »).
  factory FavoriteRef.fromKey(String key) {
    final sep = key.indexOf(':');
    final id = key.substring(sep + 1);
    return key.substring(0, sep) == FavoriteKind.post.name
        ? FavoriteRef.post(id)
        : FavoriteRef.offer(id);
  }

  final FavoriteKind kind;
  final String id;

  /// Identifiant unique, par exemple « offer:123 ».
  String get key => '${kind.name}:$id';

  /// Type attendu par /collections/{id}/items/{type}/{itemId}.
  String get apiType => kind == FavoriteKind.post ? 'POST' : 'OFFER';
}
