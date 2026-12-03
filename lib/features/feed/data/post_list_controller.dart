import 'dart:math' show max;
import 'dart:async';

import 'package:playshop_app/core/security/session_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/domain/post_source.dart';

/// Publications d'un profil ou d'une boutique, page par page.
final postListProvider = AsyncNotifierProvider.autoDispose
    .family<PostListController, List<Post>, PostSource>(PostListController.new);

class PostListController extends AsyncNotifier<List<Post>> {
  PostListController(this.source);

  final PostSource source;
  String? _cursor;
  bool _loadingMore = false;

  FeedRepository get _repo => ref.read(feedRepositoryProvider);

  Future<FeedPage> _fetch({String? cursor}) => switch (source.kind) {
    PostSourceKind.user => _repo.byUser(source.id, cursor: cursor),
    PostSourceKind.shop => _repo.byShop(source.id, cursor: cursor),
  };

  @override
  Future<List<Post>> build() async {
    final session = ref.watch(sessionControllerProvider);
    if (session == SessionStatus.unknown) {
      return Completer<List<Post>>().future; // on attend le jeton
    }
    final page = await _fetch();
    _cursor = page.nextCursor;
    return page.items;
  }

  /// Page suivante. En cas d'erreur on garde la liste : on réessaiera
  /// au prochain défilement.
  Future<void> loadMore() async {
    if (_loadingMore || _cursor == null || state.value == null) return;
    _loadingMore = true;
    try {
      final page = await _fetch(cursor: _cursor);
      _cursor = page.nextCursor;
      final current = state.value ?? const <Post>[];
      final known = {for (final p in current) p.id};
      state = AsyncData([
        ...current,
        for (final p in page.items)
          if (!known.contains(p.id)) p,
      ]);
    } catch (_) {
      // Rien : la liste affichée reste valable.
    } finally {
      _loadingMore = false;
    }
  }

  void _update(String id, Post Function(Post) change) {
    final list = state.value;
    if (list == null) return;
    state = AsyncData([for (final p in list) p.id == id ? change(p) : p]);
  }

  /// J'aime optimiste, avec retour en arrière si le serveur refuse.
  Future<void> toggleLike(String id) async {
    final before = state.value?.where((p) => p.id == id).firstOrNull;
    if (before == null) return;
    final on = !before.likedByMe;
    _update(
      id,
      (p) => p.copyWith(
        likedByMe: on,
        likeCount: max(0, p.likeCount + (on ? 1 : -1)),
      ),
    );
    try {
      final r = await _repo.setLiked(id, on);
      _update(id, (p) => p.copyWith(likedByMe: r.active, likeCount: r.count));
    } catch (_) {
      _update(
        id,
        (p) => p.copyWith(
          likedByMe: before.likedByMe,
          likeCount: before.likeCount,
        ),
      );
    }
  }

  Future<bool> remove(String id) async {
    try {
      await _repo.delete(id);
    } catch (_) {
      return false;
    }
    final list = state.value;
    if (list != null) state = AsyncData([...list.where((p) => p.id != id)]);
    // Le fil et les grilles se rechargent sans cette publication.
    ref.invalidate(feedControllerProvider);
    switch (source.kind) {
      case PostSourceKind.user:
        ref.invalidate(userPostsProvider(source.id));
      case PostSourceKind.shop:
        ref.invalidate(shopPostsProvider(source.id));
    }
    return true;
  }
}
