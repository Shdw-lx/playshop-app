import 'dart:convert';

import 'package:playshop_app/features/feed/domain/comment.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Version de développement : les commentaires restent sur l'appareil, donc
/// tous écrits par l'utilisateur lui-même (isMine).
class LocalCommentRepository implements CommentRepository {
  static String _key(String postId) => 'comments.$postId';

  Future<List<Comment>> _read(String postId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key(postId));
      if (raw == null) return const [];
      return [
        for (final m in jsonDecode(raw) as List)
          _fromJson(postId, m as Map<String, dynamic>),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> _write(String postId, List<Comment> items) async {
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.setString(
      _key(postId),
      jsonEncode([for (final c in items) _toJson(c)]),
    );
    if (!ok) throw StateError('Stockage plein.');
  }

  @override
  Future<List<Comment>> list(String postId) => _read(postId);

  @override
  Future<Comment> add(
    String postId, {
    required String text,
    required String authorName,
    String? authorHandle,
  }) async {
    final now = DateTime.now();
    final comment = Comment(
      id: now.microsecondsSinceEpoch.toString(),
      postId: postId,
      authorName: authorName,
      authorHandle: authorHandle,
      text: text,
      createdAt: now,
      isMine: true,
    );
    await _write(postId, [...await _read(postId), comment]);
    return comment;
  }

  @override
  Future<void> delete(String postId, String id) async {
    final next = [
      for (final c in await _read(postId))
        if (c.id != id) c,
    ];
    await _write(postId, next);
  }

  Map<String, dynamic> _toJson(Comment c) => {
    'id': c.id,
    'name': c.authorName,
    'handle': c.authorHandle,
    'text': c.text,
    'at': c.createdAt.toIso8601String(),
  };

  Comment _fromJson(String postId, Map<String, dynamic> m) => Comment(
    id: m['id'] as String,
    postId: postId,
    authorName: m['name'] as String,
    authorHandle: m['handle'] as String?,
    text: m['text'] as String,
    createdAt: DateTime.parse(m['at'] as String),
    isMine: true,
  );
}
