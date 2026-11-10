import 'package:playshop_app/features/auth/domain/profile_repository.dart';
import 'package:playshop_app/features/feed/data/feed_local_store.dart';
import 'package:playshop_app/features/feed/domain/post.dart';

/// Implémentation de développement : tout reste sur l'appareil.
class LocalFeedRepository implements FeedRepository {
  LocalFeedRepository(this._store, this._loadMe);

  final FeedLocalStore _store;
  final Future<UserProfile?> Function() _loadMe;

  @override
  Future<List<Post>> feed() => _store.read();

  @override
  Future<Post> create(PostDraft draft) async {
    final me = await _loadMe();
    final now = DateTime.now();
    final post = Post(
      id: now.microsecondsSinceEpoch.toString(),
      authorName: me?.displayName ?? '',
      authorHandle: me?.handle,
      text: draft.text.trim(),
      imageBytes: draft.imageBytes,
      createdAt: now,
      isMine: true,
    );
    await _store.write([post, ...await _store.read()]);
    return post;
  }

  @override
  Future<Post> toggleLike(String id) async {
    final all = await _store.read();
    late Post updated;
    final next = [
      for (final p in all)
        if (p.id == id)
          updated = p.copyWith(
            likedByMe: !p.likedByMe,
            likeCount: p.likedByMe ? p.likeCount - 1 : p.likeCount + 1,
          )
        else
          p,
    ];
    await _store.write(next);
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    final all = await _store.read();
    await _store.write([
      for (final p in all)
        if (p.id != id) p,
    ]);
  }
}
