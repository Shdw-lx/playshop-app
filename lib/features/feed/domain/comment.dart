/// Un commentaire sous une publication.
class Comment {
  const Comment({
    required this.id,
    required this.postId,
    required this.authorName,
    required this.text,
    required this.createdAt,
    this.authorHandle,
    this.authorAvatarUrl,
    this.isMine = false,
  });

  final String id;
  final String postId;
  final String authorName;
  final String? authorHandle;
  final String? authorAvatarUrl;
  final String text;
  final DateTime createdAt;
  final bool isMine;
}

abstract class CommentRepository {
  Future<List<Comment>> list(String postId);
  Future<void> add(String postId, String text);
  Future<void> delete(String postId, String id);
}
