import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/favorites/domain/favorite_ref.dart';
import 'package:playshop_app/features/favorites/presentation/widgets/share_sheet.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/open_author.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/comments_sheet.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/media_ratio.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/post_actions.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/post_header.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/post_product_strip.dart';
import 'package:playshop_app/shared/widgets/ps_confirm_dialog.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Publication : auteur, texte, photo au format de l'image, offre, actions.
class PostCard extends ConsumerWidget {
  const PostCard({super.key, required this.post});

  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;
    final controller = ref.read(feedControllerProvider.notifier);
    final product = post.product;
    final image = post.imageUrls.firstOrNull;

    Future<void> delete() async {
      final sure = await confirmDestructive(
        context,
        title: l10n.postDeleteConfirm,
        confirmLabel: l10n.postDelete,
      );
      if (!sure || !context.mounted) return;
      final ok = await controller.remove(post.id);
      if (!ok && context.mounted) PsToast.error(context, l10n.postDeleteError);
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: PsGlass.fill,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: PsGlass.border),
      ),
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
                style: PsText.body.copyWith(height: 1.45, color: p.textPrimary),
              ),
            ),
          if (image != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
              child: MediaRatio(
                url: image,
                builder: (_, ratio) => AspectRatio(
                  aspectRatio: ratio,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Semantics(
                      image: true,
                      label: l10n.postImageSemantic,
                      child: PsMediaFrame(
                        gradient: PsBrand.fallbackMedia,
                        imageUrl: image,
                        radius: 0,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (product != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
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
