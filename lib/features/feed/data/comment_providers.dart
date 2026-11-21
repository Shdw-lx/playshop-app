import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/network/dio_client.dart';
import 'package:playshop_app/features/feed/data/dio_comment_repository.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/comment.dart';

final commentRepositoryProvider = Provider<CommentRepository>(
  (ref) => DioCommentRepository(ref.watch(dioProvider)),
);

/// Commentaires d'une publication (ordre du serveur).
final commentsProvider = FutureProvider.autoDispose
    .family<List<Comment>, String>(
      (ref, postId) => ref.watch(commentRepositoryProvider).list(postId),
    );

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
        ref.invalidate(commentsProvider(postId));
      };
    });
