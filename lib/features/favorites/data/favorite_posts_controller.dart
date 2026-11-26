import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/features/favorites/data/favorite_providers.dart';
import 'package:playshop_app/features/favorites/domain/favorite_ref.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/post.dart';

/// Les publications gardées, retrouvées une par une sur le serveur
/// (la plus récemment gardée d'abord). Sert à la grille et au mode immersif.
final favoritePostsProvider =
    AsyncNotifierProvider.autoDispose<FavoritePostsController, List<Post>>(
      FavoritePostsController.new,
    );

class FavoritePostsController extends AsyncNotifier<List<Post>> {
  @override
  Future<List<Post>> build() async {
    final prefix = '${FavoriteKind.post.name}:';
    final repo = ref.read(feedRepositoryProvider);
    final ids = [
      for (final k in ref.watch(favoritesProvider).toList().reversed)
        if (k.startsWith(prefix)) k.substring(prefix.length),
    ];

    Future<Post?> fetch(String id) async {
      try {
        return await repo.byId(id);
      } catch (_) {
        return null; // supprimée ou introuvable : on l'ignore
      }
    }

    final found = await Future.wait(ids.map(fetch));
    return [for (final p in found) ?p];
  }

  void _replace(Post post) {
    final list = state.value;
    if (list == null) return;
    state = AsyncData([for (final p in list) p.id == post.id ? post : p]);
  }

  void toggleLike(String id) {
    final post = state.value?.where((p) => p.id == id).firstOrNull;
    if (post == null) return;
    final liked = !post.likedByMe;
    _replace(
      post.copyWith(
        likedByMe: liked,
        likeCount: post.likeCount + (liked ? 1 : -1),
      ),
    );
    ref
        .read(feedRepositoryProvider)
        .setLiked(id, liked)
        .then(
          (s) =>
              _replace(post.copyWith(likedByMe: s.active, likeCount: s.count)),
          onError: (Object _) => _replace(post),
        );
  }

  Future<bool> remove(String id) async {
    try {
      await ref.read(feedRepositoryProvider).delete(id);
    } catch (_) {
      return false;
    }
    state = AsyncData([
      for (final p in state.value ?? const <Post>[])
        if (p.id != id) p,
    ]);
    return true;
  }
}
