import 'package:dio/dio.dart';
import 'package:playshop_app/core/network/absolute_url.dart';
import 'package:playshop_app/core/network/api_endpoints.dart';
import 'package:playshop_app/features/feed/domain/comment.dart';

/// Commentaires RÉELS. On lit la première page (50) pour l'instant.
/// Commentaires RÉELS, 20 par page.
class DioCommentRepository implements CommentRepository {
  DioCommentRepository(this._dio);

  final Dio _dio;

  static const _pageSize = 20;

  @override
  Future<CommentPage> list(String postId, {int page = 0}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiEndpoints.postComments(postId),
      queryParameters: {'page': page, 'size': _pageSize},
    );
    final items = [
      for (final m in (res.data?['items'] as List<dynamic>?) ?? const [])
        if (m is Map<String, dynamic>) _comment(postId, m),
    ];
    return CommentPage(items, hasNext: res.data?['hasNext'] as bool? ?? false);
  }

  @override
  Future<void> add(String postId, String text) async {
    await _dio.post<void>(
      ApiEndpoints.postComments(postId),
      data: {'text': text.trim()},
    );
  }

  @override
  Future<void> delete(String postId, String id) async {
    await _dio.delete<void>(ApiEndpoints.postComment(postId, id));
  }

  Comment _comment(String postId, Map<String, dynamic> m) {
    final a = m['author'] is Map
        ? Map<String, dynamic>.from(m['author'] as Map)
        : const <String, dynamic>{};
    final avatar = a['avatarUrl'];
    return Comment(
      id: m['id'] as String,
      postId: postId,
      authorName: a['name'] as String? ?? '',
      authorHandle: a['handle'] as String?,
      authorAvatarUrl: avatar is String && avatar.isNotEmpty
          ? absoluteUrl(_dio, avatar)
          : null,
      text: m['text'] as String? ?? '',
      createdAt:
          DateTime.tryParse(m['createdAt'] as String? ?? '')?.toLocal() ??
          DateTime.fromMillisecondsSinceEpoch(0),
      isMine: m['mine'] as bool? ?? false,
    );
  }
}
