import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/features/auth/presentation/widgets/sign_in_gate.dart';
import 'package:playshop_app/features/favorites/data/favorite_providers.dart';
import 'package:playshop_app/features/favorites/domain/favorite_ref.dart';
import 'package:playshop_app/features/favorites/presentation/widgets/favorite_actions.dart';
import 'package:playshop_app/features/favorites/presentation/widgets/share_sheet.dart';
import 'package:playshop_app/features/feed/domain/feed_rows.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/open_author.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/comments_sheet.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_avatar.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_audio.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_caption.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_frame.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_gallery.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_options_sheet.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_rail.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_sound_pill.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/post_product_strip.dart';
import 'package:playshop_app/features/profile/data/profile_providers.dart';
import 'package:playshop_app/shared/widgets/blurred_cover.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';
import 'package:playshop_app/shared/widgets/ps_confirm_dialog.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Une page plein écran du fil immersif (maquette 08).
class ImmersivePage extends ConsumerWidget {
  const ImmersivePage({
    super.key,
    required this.post,
    required this.onLike,
    required this.onRemove,
    required this.active,
  });

  final Post post;
  final VoidCallback onLike;
  final Future<bool> Function() onRemove;
  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Mes publications suivent mon profil (nom et avatar à jour).
    final me = post.isMine ? ref.watch(myProfileProvider).value : null;
    final name = me?.displayName ?? post.authorName;
    final image = post.imageUrls.isEmpty ? null : post.imageUrls.first;
    final textOffer = isTextWithOffer(post);
    final hasMedia = !textOffer && (image != null || post.videoUrl != null);
    final product = post.product;
    final l10n = AppLocalizations.of(context);
    final item = FavoriteRef.post(post.id);
    final saved = ref.watch(isFavoriteProvider(item.key));

    Future<void> like() async {
      if (!await requireSignedIn(context, ref)) return;
      onLike();
    }

    Future<void> deletePost() async {
      final ok = await confirmDestructive(
        context,
        title: l10n.postDeleteConfirm,
        confirmLabel: l10n.postDelete,
      );
      if (!ok) return;
      final done = await onRemove();
      if (!done && context.mounted) {
        PsToast.error(context, l10n.postDeleteError);
      }
    }

    void options() =>
        showImmersiveOptions(context, mine: post.isMine, onDelete: deletePost);

    return ImmersiveFrame(
      media: GestureDetector(
        onDoubleTap: () {
          if (!post.likedByMe) like();
        },
        onLongPress: options,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (textOffer) ...[
              BlurredCover(url: post.product?.thumbnailUrl, decodeWidth: 64),
              if (post.sound != null)
                ImmersiveAudio(
                  key: ValueKey(post.sound!.url),
                  url: post.sound!.url,
                  active: active,
                ),
            ] else
              ImmersiveGallery(post: post, active: active),
            if (!hasMedia && post.text.isNotEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 90, 28, 200),
                  child: Text(
                    post.text,
                    textAlign: TextAlign.center,
                    maxLines: 8,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 26,
                      height: 1.3,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      lead: post.isMine
          ? null
          : ImmersiveLeadAvatar(
              avatar: FeedAvatar(
                name: name,
                url: post.authorAvatarUrl,
                size: 46,
              ),
              followLabel: l10n.immersiveFollow,
              onOpen: () => openAuthorProfile(context, post),
              onFollow: () async {
                if (!await requireSignedIn(context, ref)) return;
                if (context.mounted) showComingSoon(context);
              },
            ),
      rail: ImmersiveRail(
        children: [
          RailButton(
            label: l10n.postLike,
            count: post.likeCount,
            onTap: like,
            icon: PsIcon(PsIconName.love, outlined: !post.likedByMe, size: 24),
          ),
          RailButton(
            label: l10n.postComment,
            count: post.commentCount,
            onTap: () => showCommentsSheet(context, post.id),
            icon: const PsIcon(PsIconName.chat, outlined: true, size: 24),
          ),
          RailButton(
            label: l10n.immersiveSave,
            onTap: () async {
              if (!await requireSignedIn(context, ref)) return;
              if (context.mounted) toggleFavorite(context, ref, item);
            },
            icon: Icon(
              saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              size: 24,
              color: Colors.white,
            ),
          ),
          RailButton(
            label: l10n.postShare,
            onTap: () => showShareSheet(
              context,
              path: AppRoutes.postPath(post.id),
              item: item,
            ),
            icon: const PsIcon(PsIconName.share, outlined: true, size: 24),
          ),
        ],
      ),
      caption: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          ImmersiveAuthor(
            avatar: FeedAvatar(
              name: name,
              bytes: me?.avatarBytes,
              url: me?.avatarUrl ?? post.authorAvatarUrl,
              size: 38,
            ),
            name: name,
            showFollow: !post.isMine,
            // Mon profil ; celui d'un autre utilisateur viendra plus tard.
            onOpen: () => openAuthorProfile(context, post),
            onFollow: () async {
              if (!await requireSignedIn(context, ref)) return;
              if (context.mounted) showComingSoon(context);
            },
            onMore: options,
          ),
          if (hasMedia && post.text.isNotEmpty) ImmersiveText(post.text),
          if (post.sound != null) ImmersiveSoundPill(post.sound!.label),
          if (product != null)
            PostProductStrip(
              product: product,
              shopName: post.authorIsShop ? name : null,
              shopLogo: post.authorIsShop
                  ? FeedAvatar(
                      name: name,
                      bytes: me?.avatarBytes,
                      url: me?.avatarUrl ?? post.authorAvatarUrl,
                      size: 16,
                    )
                  : null,
            ),
        ],
      ),
    );
  }
}
