import 'dart:async';

import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/network/dio_client.dart';
import 'package:playshop_app/core/network/upload_progress.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/feed/data/dio_feed_repository.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/media/data/media_repository.dart';

final feedRepositoryProvider = Provider<FeedRepository>(
  (ref) => DioFeedRepository(
    ref.watch(dioProvider),
    ref.watch(mediaRepositoryProvider),
  ),
);

/// Une publication par identifiant (lien partagé, favoris).
final postProvider = FutureProvider.autoDispose.family<Post?, String>(
  (ref, id) => ref.watch(feedRepositoryProvider).byId(id),
);

/// Mes publications (grille du profil) : première page du serveur.
/// Publications d'un utilisateur (grille du profil) : première page.
final userPostsProvider = FutureProvider.autoDispose.family<List<Post>, String>(
  (ref, userId) async {
    final page = await ref.watch(feedRepositoryProvider).byUser(userId);
    return page.items;
  },
);

/// Publications d'une boutique (onglet de la vitrine) : première page.
final shopPostsProvider = FutureProvider.autoDispose.family<List<Post>, String>(
  (ref, shopId) async {
    final page = await ref.watch(feedRepositoryProvider).byShop(shopId);
    return page.items;
  },
);

/// Le fil : pages successives + actions (publier, aimer, supprimer).
class FeedController extends AsyncNotifier<List<Post>> {
  FeedRepository get _repo => ref.read(feedRepositoryProvider);

  String? _cursor;
  bool _loadingMore = false;

  @override
  Future<List<Post>> build() async {
    final session = ref.watch(sessionControllerProvider);
    if (session == SessionStatus.unknown) {
      // Le jeton est en cours de relecture : on ne demande rien au serveur
      // en visiteur. Quand la session change, `build` est relancé.
      return Completer<List<Post>>().future;
    }
    final page = await ref.watch(feedRepositoryProvider).feed();
    _cursor = page.nextCursor;
    return page.items;
  }

  /// Charge la page suivante (appelée quand on approche de la fin).
  Future<void> loadMore() async {
    final cursor = _cursor;
    if (cursor == null || _loadingMore) return;
    _loadingMore = true;
    try {
      final page = await _repo.feed(cursor: cursor);
      _cursor = page.nextCursor;
      final current = state.value ?? const <Post>[];
      final known = {for (final p in current) p.id};
      state = AsyncData([
        ...current,
        for (final p in page.items)
          if (!known.contains(p.id)) p,
      ]);
    } catch (_) {
      // On réessaiera au prochain défilement.
    } finally {
      _loadingMore = false;
    }
  }

  Future<Post> publish(
    PostDraft draft, {
    UploadProgress? onProgress,
    CancelToken? cancelToken,
  }) async {
    final post = await _repo.create(
      draft,
      onProgress: onProgress,
      cancelToken: cancelToken,
    );
    state = AsyncData([post, ...state.value ?? const <Post>[]]);
    ref.invalidate(userPostsProvider);
    return post;
  }

  /// J'aime « optimiste » : l'écran change tout de suite, et revient en
  /// arrière si le serveur refuse.
  Future<void> toggleLike(String id) async {
    final post = _find(id);
    if (post == null) return;
    final want = !post.likedByMe;
    int delta(bool on) => on ? 1 : -1;
    _patch(
      id,
      (p) => p.copyWith(
        likedByMe: want,
        likeCount: (p.likeCount + delta(want)).clamp(0, 1 << 30),
      ),
    );
    try {
      final s = await _repo.setLiked(id, want);
      _patch(id, (p) => p.copyWith(likedByMe: s.active, likeCount: s.count));
    } catch (_) {
      _patch(
        id,
        (p) => p.copyWith(
          likedByMe: !want,
          likeCount: (p.likeCount - delta(want)).clamp(0, 1 << 30),
        ),
      );
    }
  }

  /// Après l'ajout ou la suppression d'un commentaire.
  void adjustComments(String id, int delta) => _patch(
    id,
    (p) => p.copyWith(commentCount: (p.commentCount + delta).clamp(0, 1 << 30)),
  );

  /// Vrai si la publication est bien supprimée.
  Future<bool> remove(String id) async {
    try {
      await _repo.delete(id);
    } catch (_) {
      return false;
    }
    state = AsyncData([
      for (final p in state.value ?? const <Post>[])
        if (p.id != id) p,
    ]);
    ref.invalidate(userPostsProvider);
    return true;
  }

  Post? _find(String id) {
    for (final p in state.value ?? const <Post>[]) {
      if (p.id == id) return p;
    }
    return null;
  }

  void _patch(String id, Post Function(Post) change) {
    final list = state.value;
    if (list == null) return;
    state = AsyncData([for (final p in list) p.id == id ? change(p) : p]);
  }
}

final feedControllerProvider =
    AsyncNotifierProvider<FeedController, List<Post>>(FeedController.new);
