import 'dart:typed_data';

/// Une publication du fil.
class Post {
  const Post({
    required this.id,
    required this.authorName,
    required this.text,
    required this.createdAt,
    this.authorHandle,
    this.imageBytes,
    this.likeCount = 0,
    this.commentCount = 0,
    this.likedByMe = false,
    this.isMine = false,
  });

  final String id;
  final String authorName;
  final String? authorHandle;
  final String text;
  final DateTime createdAt;
  final Uint8List? imageBytes;
  final int likeCount;
  final int commentCount;
  final bool likedByMe;
  final bool isMine;

  Post copyWith({int? likeCount, bool? likedByMe, int? commentCount}) => Post(
    id: id,
    authorName: authorName,
    authorHandle: authorHandle,
    text: text,
    createdAt: createdAt,
    imageBytes: imageBytes,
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

/// Contrat du fil. L'API réelle viendra remplacer l'implémentation locale.
abstract class FeedRepository {
  Future<List<Post>> feed();
  Future<Post> create(PostDraft draft);
  Future<Post> toggleLike(String id);
  Future<void> delete(String id);
}
