import 'dart:math' show max;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/post_actions.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/post_header.dart';
import 'package:playshop_app/shared/widgets/ps_glow_card.dart';
import 'package:playshop_app/features/feed/data/comment_providers.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/comments_sheet.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/features/favorites/domain/favorite_ref.dart';
import 'package:playshop_app/features/favorites/presentation/widgets/share_sheet.dart';

/// Publication : auteur, texte, photo pleine largeur, actions.
class PostCard extends ConsumerWidget {
  const PostCard({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(feedControllerProvider.notifier);
    final shown = post.copyWith(
      commentCount: max(
        post.commentCount,
        ref.watch(commentCountProvider(post.id)),
      ),
    );

    return PsGlowCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 6, 0),
            child: PostHeader(
              post: post,
              onDelete: () => controller.remove(post.id),
            ),
          ),
          if (post.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Text(
                post.text,
                style: const TextStyle(
                  fontSize: 15.5,
                  height: 1.45,
                  color: Colors.white,
                ),
              ),
            ),
          if (post.imageBytes != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Image.memory(
                  post.imageBytes!,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  semanticLabel: l10n.postImageSemantic,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: PostActions(
              post: shown,
              onLike: () => controller.toggleLike(post.id),
              onComment: () => showCommentsSheet(context, post.id),
              onShare: () => showShareSheet(
                context,
                path: AppRoutes.postPath(post.id),
                item: FavoriteRef.post(post.id),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
