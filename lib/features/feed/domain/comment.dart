/// Un commentaire sous une publication.
class Comment {
  const Comment({
    required this.id,
    required this.postId,
    required this.authorName,
    required this.text,
    required this.createdAt,
    this.authorHandle,
    this.isMine = false,
  });

  final String id;
  final String postId;
  final String authorName;
  final String? authorHandle;
  final String text;
  final DateTime createdAt;
  final bool isMine;
}

/// Contrat des commentaires. L'API réelle remplacera la version locale.
abstract class CommentRepository {
  Future<List<Comment>> list(String postId);
  Future<Comment> add(
    String postId, {
    required String text,
    required String authorName,
    String? authorHandle,
  });
  Future<void> delete(String postId, String id);
}
