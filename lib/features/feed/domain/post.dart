import 'dart:typed_data';

import 'package:playshop_app/shared/utils/format_price.dart';

/// Carte de l'offre annoncée par une publication.
class PostProduct {
  const PostProduct({
    required this.id,
    required this.name,
    required this.price,
    required this.currencyCode,
    this.thumbnailUrl,
  });

  final String id;
  final String name;
  final int price;
  final String currencyCode;
  final String? thumbnailUrl;

  String priceLabel(String locale) =>
      formatPrice(price, currencyCode: currencyCode, locale: locale);
}

/// Une publication du fil.
class Post {
  const Post({
    required this.id,
    required this.authorName,
    required this.text,
    required this.createdAt,
    this.authorHandle,
    this.authorAvatarUrl,
    this.imageUrls = const [],
    this.product,
    this.likeCount = 0,
    this.commentCount = 0,
    this.likedByMe = false,
    this.isMine = false,
    this.authorId,
  });

  final String id;
  final String authorName;
  final String? authorHandle;
  final String? authorAvatarUrl;
  final String text;
  final DateTime createdAt;
  final List<String> imageUrls;
  final PostProduct? product;
  final int likeCount;
  final int commentCount;
  final bool likedByMe;
  final bool isMine;
  final String? authorId;

  Post copyWith({int? likeCount, bool? likedByMe, int? commentCount}) => Post(
    id: id,
    authorId: authorId,
    authorName: authorName,
    authorHandle: authorHandle,
    authorAvatarUrl: authorAvatarUrl,
    text: text,
    createdAt: createdAt,
    imageUrls: imageUrls,
    product: product,
    likeCount: likeCount ?? this.likeCount,
    commentCount: commentCount ?? this.commentCount,
    likedByMe: likedByMe ?? this.likedByMe,
    isMine: isMine,
  );
}

/// Ce que l'utilisateur saisit pour publier.
class PostDraft {
  const PostDraft({this.text = '', this.imageBytes});
  final String text;
  final Uint8List? imageBytes;

  bool get isEmpty => text.trim().isEmpty && imageBytes == null;
}

/// Une page du fil et le curseur de la suivante (null = c'est fini).
class FeedPage {
  const FeedPage(this.items, this.nextCursor);
  final List<Post> items;
  final String? nextCursor;
}

/// Réponse du serveur à un j'aime / un « garder ».
class InteractionState {
  const InteractionState({required this.active, required this.count});
  final bool active;
  final int count;
}

abstract class FeedRepository {
  Future<FeedPage> feed({String? cursor});

  /// Publications d'un utilisateur (profil), plus récentes d'abord.
  Future<FeedPage> byUser(String userId, {String? cursor});
  Future<Post?> byId(String id);
  Future<Post> create(PostDraft draft);
  Future<InteractionState> setLiked(String id, bool active);
  Future<void> delete(String id);
}
