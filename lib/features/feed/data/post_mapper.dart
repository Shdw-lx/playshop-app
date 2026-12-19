import 'package:dio/dio.dart';
import 'package:playshop_app/core/network/absolute_url.dart';
import 'package:playshop_app/features/feed/domain/post.dart';

String? _str(Object? v) {
  if (v is! String) return null;
  final t = v.trim();
  return t.isEmpty ? null : t;
}

/// PostResponse du serveur → Post.
Post postFromJson(Map<String, dynamic> m, Dio dio) {
  final author = m['author'] is Map
      ? Map<String, dynamic>.from(m['author'] as Map)
      : const <String, dynamic>{};
  final avatar = _str(author['avatarUrl']);
  final product = m['product'];
  final media = m['media'];
  // Une vidéo : on garde son adresse, et son aperçu sert d'image.
  final images = <String>[];
  String? videoUrl;
  Duration? videoDuration;
  if (media is List) {
    for (final x in media) {
      if (x is! Map) continue;
      final url = _str(x['url']);
      if (x['kind']?.toString().toUpperCase() == 'VIDEO') {
        final ms = x['durationMs'];
        if (ms is num) videoDuration ??= Duration(milliseconds: ms.toInt());
        if (url != null) videoUrl ??= absoluteUrl(dio, url);
        final thumb = _str(x['thumbnailUrl']);
        if (thumb != null) images.add(absoluteUrl(dio, thumb));
      } else if (url != null) {
        images.add(absoluteUrl(dio, url));
      }
    }
  }
  final s = m['sound'];
  PostSound? sound;
  if (s is Map && s['url'] is String && (s['url'] as String).isNotEmpty) {
    sound = PostSound(
      title: _str(s['title']) ?? '',
      artist: _str(s['artist']) ?? '',
      url: absoluteUrl(dio, s['url'] as String),
    );
  }
  return Post(
    id: m['id'] as String,
    authorId: _str(author['id']),
    authorIsShop: _str(author['type']) == 'SHOP',
    authorName: _str(author['name']) ?? '',
    authorHandle: _str(author['handle']),
    authorAvatarUrl: avatar == null ? null : absoluteUrl(dio, avatar),
    text: _str(m['text']) ?? '',
    createdAt:
        DateTime.tryParse(_str(m['createdAt']) ?? '')?.toLocal() ??
        DateTime.fromMillisecondsSinceEpoch(0),
    imageUrls: images,
    videoUrl: videoUrl,
    sound: sound,
    product: product is Map ? _product(Map.from(product), dio) : null,
    likeCount: (m['likeCount'] as num?)?.toInt() ?? 0,
    commentCount: (m['commentCount'] as num?)?.toInt() ?? 0,
    likedByMe: m['likedByMe'] as bool? ?? false,
    isMine: m['mine'] as bool? ?? false,
    videoDuration: videoDuration,
  );
}

PostProduct _product(Map<dynamic, dynamic> p, Dio dio) {
  final thumb = _str(p['thumbnailUrl']);
  return PostProduct(
    id: p['id'] as String,
    name: _str(p['name']) ?? '',
    price: (p['price'] as num?)?.toInt() ?? 0,
    currencyCode: _str(p['currency']) ?? 'XAF',
    thumbnailUrl: thumb == null ? null : absoluteUrl(dio, thumb),
  );
}
