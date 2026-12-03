import 'package:playshop_app/features/feed/domain/post.dart';

/// Annonce d'offre : un produit, sans texte, dont l'unique image est celle du
/// produit (publication créée automatiquement avec l'offre).
bool isOfferAnnouncement(Post p) {
  final product = p.product;
  return product != null &&
      p.text.isEmpty &&
      p.videoUrl == null &&
      p.imageUrls.length == 1 &&
      p.imageUrls.first == product.thumbnailUrl;
}

/// Range le fil en lignes : deux publications côte à côte, une offre seule
/// sur toute la ligne. Une offre ne coupe jamais une paire en cours.
List<List<Post>> feedRows(List<Post> posts) {
  final rows = <List<Post>>[];
  final held = <Post>[];
  Post? pending;
  for (final p in posts) {
    if (isOfferAnnouncement(p)) {
      pending == null ? rows.add([p]) : held.add(p);
    } else if (pending == null) {
      pending = p;
    } else {
      rows.add([pending, p]);
      pending = null;
      rows.addAll(held.map((h) => [h]));
      held.clear();
    }
  }
  if (pending != null) rows.add([pending]);
  rows.addAll(held.map((h) => [h]));
  return rows;
}
