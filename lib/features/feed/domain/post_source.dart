/// D'où viennent les publications que l'on parcourt : un profil ou une boutique.
enum PostSourceKind { user, shop }

class PostSource {
  const PostSource(this.kind, this.id);

  /// `kind` vient du chemin : « shop » = boutique, tout le reste = profil.
  factory PostSource.fromPath(String? kind, String id) => PostSource(
    kind == PostSourceKind.shop.name
        ? PostSourceKind.shop
        : PostSourceKind.user,
    id,
  );

  final PostSourceKind kind;
  final String id;

  @override
  bool operator ==(Object other) =>
      other is PostSource && other.kind == kind && other.id == id;

  @override
  int get hashCode => Object.hash(kind, id);
}
