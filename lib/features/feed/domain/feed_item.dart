import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/feed/domain/post.dart';

/// Une entrée du fil : une publication OU une offre.
sealed class FeedItem {
  const FeedItem();
  DateTime get createdAt;
}

class PostItem extends FeedItem {
  const PostItem(this.post);
  final Post post;
  @override
  DateTime get createdAt => post.createdAt;
}

class OfferItem extends FeedItem {
  const OfferItem(this.offer);
  final Offer offer;
  @override
  DateTime get createdAt => offer.createdAt;
}
