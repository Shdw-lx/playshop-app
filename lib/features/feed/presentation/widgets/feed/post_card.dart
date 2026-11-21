import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/favorites/domain/favorite_ref.dart';
import 'package:playshop_app/features/favorites/presentation/widgets/share_sheet.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/open_author.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/comments_sheet.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/post_actions.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/post_header.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/post_product_strip.dart';
import 'package:playshop_app/shared/widgets/ps_glow_card.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Publication : auteur, texte, photo pleine largeur, offre, actions.
class PostCard extends ConsumerWidget {
  const PostCard({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(feedControllerProvider.notifier);
    final product = post.product;

    Future<void> delete() async {
      final ok = await controller.remove(post.id);
      if (!ok && context.mounted) PsToast.error(context, l10n.postDeleteError);
    }

    return PsGlowCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 6, 0),
            child: PostHeader(
              post: post,
              onDelete: delete,
              onOpen: () => openAuthorProfile(context, post),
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
          if (post.imageUrls.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Semantics(
                  image: true,
                  label: l10n.postImageSemantic,
                  child: PsMediaFrame(
                    gradient: PsBrand.fallbackMedia,
                    imageUrl: post.imageUrls.first,
                    radius: 0,
                  ),
                ),
              ),
            ),
          if (product != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: PostProductStrip(product: product),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: PostActions(
              post: post,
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
