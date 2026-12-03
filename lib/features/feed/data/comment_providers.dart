import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/network/dio_client.dart';
import 'package:playshop_app/features/feed/data/dio_comment_repository.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/comment.dart';

final commentRepositoryProvider = Provider<CommentRepository>(
  (ref) => DioCommentRepository(ref.watch(dioProvider)),
);

/// Commentaires d'une publication, page par page (ordre du serveur).
final commentsProvider = AsyncNotifierProvider.autoDispose
    .family<CommentsController, List<Comment>, String>(CommentsController.new);

class CommentsController extends AsyncNotifier<List<Comment>> {
  CommentsController(this.postId);

  final String postId;
  int _nextPage = 1;
  bool _hasNext = false;
  bool _loadingMore = false;

  CommentRepository get _repo => ref.read(commentRepositoryProvider);

  @override
  Future<List<Comment>> build() async {
    final page = await _repo.list(postId);
    _nextPage = 1;
    _hasNext = page.hasNext;
    return page.items;
  }

  /// Page suivante, sans doublons. En cas d'erreur on garde la liste.
  Future<void> loadMore() async {
    if (!_hasNext || _loadingMore || state.value == null) return;
    _loadingMore = true;
    try {
      final page = await _repo.list(postId, page: _nextPage);
      _nextPage++;
      _hasNext = page.hasNext;
      final current = state.value ?? const <Comment>[];
      final known = {for (final c in current) c.id};
      state = AsyncData([
        ...current,
        for (final c in page.items)
          if (!known.contains(c.id)) c,
      ]);
    } catch (_) {
      // On réessaiera au prochain défilement.
    } finally {
      _loadingMore = false;
    }
  }

  /// Retire une ligne sans recharger la liste.
  void removeLocal(String id) {
    final list = state.value;
    if (list == null) return;
    state = AsyncData([...list.where((c) => c.id != id)]);
  }
}

/// Publie un commentaire ; le compteur de la publication suit.
final addCommentProvider =
    Provider<Future<void> Function(String postId, String text)>((ref) {
      return (postId, text) async {
        await ref.read(commentRepositoryProvider).add(postId, text);
        ref.read(feedControllerProvider.notifier).adjustComments(postId, 1);
        ref.invalidate(commentsProvider(postId));
      };
    });

final deleteCommentProvider =
    Provider<Future<void> Function(String postId, String id)>((ref) {
      return (postId, id) async {
        await ref.read(commentRepositoryProvider).delete(postId, id);
        ref.read(feedControllerProvider.notifier).adjustComments(postId, -1);
        ref.read(commentsProvider(postId).notifier).removeLocal(id);
      };
    });
