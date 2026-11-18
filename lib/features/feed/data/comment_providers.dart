import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/features/feed/data/local_comment_repository.dart';
import 'package:playshop_app/features/feed/domain/comment.dart';

final commentRepositoryProvider = Provider<CommentRepository>(
  (ref) => LocalCommentRepository(),
);

/// Commentaires d'une publication, du plus ancien au plus récent.
final commentsProvider = FutureProvider.autoDispose
    .family<List<Comment>, String>(
      (ref, postId) => ref.watch(commentRepositoryProvider).list(postId),
    );

/// Nombre de commentaires (pour les compteurs du fil).
final commentCountProvider = Provider.autoDispose.family<int, String>(
  (ref, postId) => ref.watch(commentsProvider(postId)).value?.length ?? 0,
);

/// Publie un commentaire au nom de l'utilisateur connecté.
final addCommentProvider =
    Provider<Future<void> Function(String postId, String text)>((ref) {
      return (postId, text) async {
        final me = await ref.read(myProfileProvider.future);
        await ref
            .read(commentRepositoryProvider)
            .add(
              postId,
              text: text.trim(),
              authorName: me.displayName,
              authorHandle: me.handle,
            );
        ref.invalidate(commentsProvider(postId));
      };
    });

final deleteCommentProvider =
    Provider<Future<void> Function(String postId, String id)>((ref) {
      return (postId, id) async {
        await ref.read(commentRepositoryProvider).delete(postId, id);
        ref.invalidate(commentsProvider(postId));
      };
    });
