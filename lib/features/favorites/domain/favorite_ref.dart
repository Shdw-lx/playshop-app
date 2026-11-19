enum FavoriteKind { offer, post }

/// Ce qu'on peut garder : une offre ou une publication.
class FavoriteRef {
  const FavoriteRef.offer(this.id) : kind = FavoriteKind.offer;
  const FavoriteRef.post(this.id) : kind = FavoriteKind.post;

  final FavoriteKind kind;
  final String id;

  /// Identifiant unique, par exemple « offer:123 ».
  String get key => '${kind.name}:$id';
}
