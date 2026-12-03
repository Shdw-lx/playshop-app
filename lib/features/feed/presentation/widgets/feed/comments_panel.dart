import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/data/comment_providers.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/comment_composer.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/comment_tile.dart';

/// Les commentaires d'une publication (maquette 30) : titre, liste, saisie.
/// Utilisé dans la feuille du bas (téléphone) et à côté du média (ordinateur).
class CommentsPanel extends ConsumerWidget {
  const CommentsPanel({super.key, required this.postId});

  final String postId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final comments = ref.watch(commentsProvider(postId));
    final items = comments.value ?? const [];

    Widget centered(Widget child) => Center(
      child: Padding(padding: const EdgeInsets.all(24), child: child),
    );

    Widget body() {
      if (comments.isLoading && items.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (comments.hasError && items.isEmpty) {
        return centered(
          Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              Text(
                l10n.commentsLoadError,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14.5, color: PsBrand.bodyText),
              ),
              TextButton(
                onPressed: () => ref.invalidate(commentsProvider(postId)),
                child: Text(l10n.actionRetry),
              ),
            ],
          ),
        );
      }
      if (items.isEmpty) {
        return centered(
          Text(
            l10n.commentsEmpty,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14.5, color: PsBrand.bodyText),
          ),
        );
      }
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (_, i) {
          if (i == items.length - 1) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => ref.read(commentsProvider(postId).notifier).loadMore(),
            );
          }
          return CommentTile(
            key: ValueKey(items[i].id),
            comment: items[i],
            onDelete: () =>
                ref.read(deleteCommentProvider)(postId, items[i].id),
          );
        },
      );
    }

    return Column(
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
    );
  }
}
