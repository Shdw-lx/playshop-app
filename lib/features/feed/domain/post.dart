import 'dart:typed_data';

import 'package:playshop_app/features/feed/domain/video_edit.dart';
import 'package:playshop_app/shared/utils/format_price.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:playshop_app/core/network/upload_progress.dart';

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

/// Durée maximale d'une vidéo publiée.
const maxPostVideo = Duration(seconds: 45);

/// Vidéo choisie, pas encore envoyée.
/// Vidéo choisie, pas encore envoyée.
class PostVideo {
  const PostVideo({
    required this.bytes,
    required this.name,
    required this.mime,
    this.duration,
    this.path,
    this.edit,
  });
  final Uint8List bytes;
  final String name;
  final String mime;
  final Duration? duration;

  /// Adresse locale du fichier (aperçu).
  final String? path;

  /// Montage décidé dans le studio (null = vidéo envoyée telle quelle).
  final VideoEdit? edit;

  PostVideo withEdit(VideoEdit e) => PostVideo(
    bytes: bytes,
    name: name,
    mime: mime,
    duration: duration,
    path: path,
    edit: e,
  );
}

/// Le son posé sur une publication.
class PostSound {
  const PostSound({
    required this.title,
    required this.artist,
    required this.url,
  });

  final String title;
  final String artist;
  final String url;

  String get label => artist.isEmpty ? title : '$title · $artist';
}

/// Une publication du fil.
class Post {
  const Post({
    required this.id,
    required this.authorName,
    required this.text,
    required this.createdAt,
    this.authorIsShop = false,
    this.authorHandle,
    this.authorAvatarUrl,
    this.imageUrls = const [],
    this.product,
    this.likeCount = 0,
    this.commentCount = 0,
    this.likedByMe = false,
    this.isMine = false,
    this.authorId,
    this.videoUrl,
    this.sound,
    this.videoDuration,
  });

  final String id;
  final bool authorIsShop;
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
  final String? videoUrl;
  final PostSound? sound;
  final Duration? videoDuration;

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
    videoUrl: videoUrl,
    sound: sound,
    videoDuration: videoDuration,
  );
}

/// Ce que l'utilisateur saisit pour publier.
/// Ce que l'utilisateur saisit pour publier.
/// `productId` + `shopId` : annonce d'une offre existante.
/// Ce que l'utilisateur saisit pour publier.
/// `productId` + `shopId` : publication liée à une offre.
class PostDraft {
  const PostDraft({
    this.text = '',
    this.images = const [],
    this.video,
    this.shopId,
    this.productId,
    this.soundId,
  });
  final String text;
  final List<Uint8List> images;
  final PostVideo? video;
  final String? shopId;
  final String? productId;
  final String? soundId;

  bool get isEmpty =>
      text.trim().isEmpty &&
      images.isEmpty &&
      video == null &&
      productId == null;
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
  Future<Post> create(
    PostDraft draft, {
    UploadProgress? onProgress,
    CancelToken? cancelToken,
  });
  Future<InteractionState> setLiked(String id, bool active);
  Future<void> delete(String id);

  /// Publications d'une boutique (vitrine), plus récentes d'abord.
  Future<FeedPage> byShop(String shopId, {String? cursor});
}
