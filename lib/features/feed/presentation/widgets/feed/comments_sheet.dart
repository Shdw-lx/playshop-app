import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/data/comment_providers.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/comment_composer.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/comment_tile.dart';

/// Panneau des commentaires d'une publication (maquette 30).
Future<void> showCommentsSheet(BuildContext context, String postId) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    useRootNavigator: true,
    backgroundColor: PsBrand.welcomeBackgroundTop,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _CommentsSheet(postId: postId),
  );
}

class _CommentsSheet extends ConsumerWidget {
  const _CommentsSheet({required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final comments = ref.watch(commentsProvider(postId));
    final items = comments.value ?? const [];
    final height = MediaQuery.sizeOf(context).height * .72;

    Widget body() {
      if (comments.isLoading && items.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (comments.hasError && items.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: [
                Text(
                  l10n.commentsLoadError,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14.5,
                    color: PsBrand.bodyText,
                  ),
                ),
                TextButton(
                  onPressed: () => ref.invalidate(commentsProvider(postId)),
                  child: Text(l10n.commentsRetry),
                ),
              ],
            ),
          ),
        );
      }
      if (items.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.commentsEmpty,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14.5, color: PsBrand.bodyText),
            ),
          ),
        );
      }
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (_, i) => CommentTile(
          key: ValueKey(items[i].id),
          comment: items[i],
          onDelete: () => ref.read(deleteCommentProvider)(postId, items[i].id),
        ),
      );
    }

    return Padding(
      // Le champ reste au-dessus du clavier.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.commentsTitle(items.length),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(child: body()),
            const Divider(height: 1, color: PsBrand.fieldBorder),
            CommentComposer(postId: postId),
          ],
        ),
      ),
    );
  }
}
