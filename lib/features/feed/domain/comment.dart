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

/// Une page de commentaires et l'info « il y en a d'autres ».
class CommentPage {
  const CommentPage(this.items, {required this.hasNext});
  final List<Comment> items;
  final bool hasNext;
}

abstract class CommentRepository {
  Future<CommentPage> list(String postId, {int page = 0});
  Future<void> add(String postId, String text);
  Future<void> delete(String postId, String id);
}
