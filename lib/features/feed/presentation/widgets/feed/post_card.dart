import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/post_actions.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/post_header.dart';

/// Carte de publication : auteur, texte, photo, actions.
class PostCard extends ConsumerWidget {
  const PostCard({super.key, required this.post});

  final Post post;

  void _soon(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).commonComingSoon)),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(feedControllerProvider.notifier);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 8, 4),
      decoration: BoxDecoration(
        color: PsBrand.fieldFill,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: PsBrand.fieldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PostHeader(post: post, onDelete: () => controller.remove(post.id)),
          if (post.text.isNotEmpty) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Text(
                post.text,
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.4,
                  color: Colors.white,
                ),
              ),
            ),
          ],
          if (post.imageBytes != null) ...[
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Image.memory(
                    post.imageBytes!,
                    fit: BoxFit.cover,
                    gaplessPlayback: true,
                    semanticLabel: l10n.postImageSemantic,
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 4),
          PostActions(
            post: post,
            onLike: () => controller.toggleLike(post.id),
            onComment: () => _soon(context),
            onShare: () => _soon(context),
          ),
        ],
      ),
    );
  }
}
