import 'package:playshop_app/features/feed/domain/post.dart';

/// La publication montre les photos de l'offre (le serveur les joint quand
/// on lie une offre sans choisir ses propres photos) : la première est la
/// miniature de l'offre.
bool _showsProductPhotos(Post p, PostProduct product) =>
    p.videoUrl == null &&
    p.imageUrls.isNotEmpty &&
    p.imageUrls.first == product.thumbnailUrl;

/// Annonce d'offre : un produit, sans texte, avec les photos de l'offre
/// (publication créée automatiquement avec l'offre).
bool isOfferAnnouncement(Post p) {
  final product = p.product;
  return product != null && p.text.isEmpty && _showsProductPhotos(p, product);
}

/// Texte lié à une offre : ce qui compte pour le lecteur, c'est le texte.
/// L'offre reste en bas.
bool isTextWithOffer(Post p) {
  final product = p.product;
  return product != null &&
      p.text.isNotEmpty &&
      _showsProductPhotos(p, product);
}

/// Durée pendant laquelle une publication porte le badge « Nouveau ».
/// À aligner sur la règle de la page Découvrir.
const newPostWindow = Duration(days: 3);

bool isNewPost(Post p) =>
    DateTime.now().difference(p.createdAt) < newPostWindow;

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
