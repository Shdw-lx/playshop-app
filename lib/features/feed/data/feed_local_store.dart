import 'dart:convert';
import 'dart:typed_data';

import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stockage local des publications de l'utilisateur (en attendant l'API).
class FeedLocalStore {
  static const _key = 'feed.mine';
  static const _maxPosts = 30;

  Future<List<Post>> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return [
        for (final e in list) _fromJson(Map<String, dynamic>.from(e as Map)),
      ];
    } catch (_) {
      return const [];
    }
  }

  /// [posts] : de la plus récente à la plus ancienne.
  Future<void> write(List<Post> posts) async {
    final prefs = await SharedPreferences.getInstance();
    var kept = posts.take(_maxPosts).toList();
    while (kept.isNotEmpty) {
      try {
        final json = jsonEncode([for (final p in kept) _toJson(p)]);
        if (await prefs.setString(_key, json)) return;
      } catch (_) {
        // Stockage plein : on retire la plus ancienne et on réessaie.
      }
      kept = kept.sublist(0, kept.length - 1);
    }
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  Map<String, dynamic> _toJson(Post p) => {
    'id': p.id,
    'authorName': p.authorName,
    'authorHandle': p.authorHandle,
    'text': p.text,
    'createdAt': p.createdAt.toIso8601String(),
    'image': p.imageBytes == null ? null : base64Encode(p.imageBytes!),
    'likeCount': p.likeCount,
    'commentCount': p.commentCount,
    'likedByMe': p.likedByMe,
  };

  Post _fromJson(Map<String, dynamic> j) {
    final image = j['image'] as String?;
    return Post(
      id: j['id'] as String,
      authorName: j['authorName'] as String? ?? '',
      authorHandle: j['authorHandle'] as String?,
      text: j['text'] as String? ?? '',
      createdAt: DateTime.parse(j['createdAt'] as String),
      imageBytes: image == null
          ? null
          : Uint8List.fromList(base64Decode(image)),
      likeCount: j['likeCount'] as int? ?? 0,
      commentCount: j['commentCount'] as int? ?? 0,
      likedByMe: j['likedByMe'] as bool? ?? false,
      isMine: true,
    );
  }
}
