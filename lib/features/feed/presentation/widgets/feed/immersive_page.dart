import 'dart:math' show max;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/feed_item.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_avatar.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_caption.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_frame.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_offer_card.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_options_sheet.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_rail.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/shared/widgets/ps_confirm_dialog.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';
import 'package:playshop_app/features/feed/data/comment_providers.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/comments_sheet.dart';
import 'package:playshop_app/features/favorites/data/favorite_providers.dart';
import 'package:playshop_app/features/favorites/domain/favorite_ref.dart';
import 'package:playshop_app/features/favorites/presentation/widgets/favorite_actions.dart';
import 'package:playshop_app/features/favorites/presentation/widgets/share_sheet.dart';

/// Une page plein écran du fil immersif : publication ou offre.
class ImmersivePage extends StatelessWidget {
  const ImmersivePage({super.key, required this.item});

  final FeedItem item;

  @override
  Widget build(BuildContext context) {
    return switch (item) {
      PostItem(:final post) => _PostPage(post: post),
      OfferItem(:final offer) => _OfferPage(offer: offer),
    };
  }
}

/// Cœur, commentaires, garder, partager (ordre de la maquette 08).
/// Cœur, commentaires, garder, partager (ordre de la maquette 08).
ImmersiveRail _rail(
  BuildContext context, {
  required VoidCallback? onLike,
  required bool saved,
  required VoidCallback onSave,
  required VoidCallback onShare,
  bool liked = false,
  int likes = 0,
  int comments = 0,
  VoidCallback? onComment,
}) {
  final l10n = AppLocalizations.of(context);
  void soon() => showComingSoon(context);
  return ImmersiveRail(
    children: [
      RailButton(
        label: l10n.postLike,
        count: likes,
        onTap: onLike ?? soon,
        icon: PsIcon(PsIconName.love, outlined: !liked, size: 30),
      ),
      RailButton(
        label: l10n.postComment,
        count: comments,
        onTap: onComment ?? soon,
        icon: const PsIcon(PsIconName.chat, outlined: true, size: 30),
      ),
      RailButton(
        label: l10n.immersiveSave,
        onTap: onSave,
        icon: Icon(
          saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          size: 30,
          color: Colors.white,
        ),
      ),
      RailButton(
        label: l10n.postShare,
        onTap: onShare,
        icon: const PsIcon(PsIconName.share, outlined: true, size: 30),
      ),
    ],
  );
}

class _PostPage extends ConsumerWidget {
  const _PostPage({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(feedControllerProvider.notifier);
    // Mes publications suivent mon profil (nom et avatar à jour).
    final me = post.isMine ? ref.watch(myProfileProvider).value : null;
    final name = me?.displayName ?? post.authorName;
    final hasImage = post.imageBytes != null;

    final l10n = AppLocalizations.of(context);
    final comments = max(
      post.commentCount,
      ref.watch(commentCountProvider(post.id)),
    );
    final item = FavoriteRef.post(post.id);
    final saved = ref.watch(isFavoriteProvider(item.key));

    void like() => controller.toggleLike(post.id);
    Future<void> deletePost() async {
      final ok = await confirmDestructive(
        context,
        title: l10n.postDeleteConfirm,
        confirmLabel: l10n.postDelete,
      );
      if (ok) await controller.remove(post.id);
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
            ImmersiveMedia(id: post.id, bytes: post.imageBytes),
            if (!hasImage && post.text.isNotEmpty)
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
      rail: _rail(
        context,
        onLike: like,
        liked: post.likedByMe,
        likes: post.likeCount,
        comments: comments,
        onComment: () => showCommentsSheet(context, post.id),
        saved: saved,
        onSave: () => toggleFavorite(context, ref, item),
        onShare: () => showShareSheet(
          context,
          path: AppRoutes.postPath(post.id),
          item: item,
        ),
      ),
      caption: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          ImmersiveWhyPill(onTap: options),
          ImmersiveAuthor(
            avatar: FeedAvatar(
              name: name,
              bytes: me?.avatarBytes,
              url: me?.avatarUrl,
              size: 38,
            ),
            name: name,
            showFollow: !post.isMine,
            // Mon profil ; celui d'un autre utilisateur viendra plus tard.
            onOpen: post.isMine
                ? () => context.go(AppRoutes.profile)
                : () => showComingSoon(context),
            onFollow: () => showComingSoon(context),
            onMore: options,
          ),
          if (hasImage && post.text.isNotEmpty) ImmersiveText(post.text),
        ],
      ),
    );
  }
}

class _OfferPage extends ConsumerWidget {
  const _OfferPage({required this.offer});

  final Offer offer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // Mon offre : « Supprimer » visible, et je ne me suis pas « Suivre ».
    final mine = ref.watch(isMyShopProvider(offer.shopId));
    final item = FavoriteRef.offer(offer.id);
    final saved = ref.watch(isFavoriteProvider(item.key));

    Future<void> deleteOffer() async {
      final ok = await confirmDestructive(
        context,
        title: l10n.offerDeleteConfirm,
        confirmLabel: l10n.postDelete,
      );
      if (!ok) return;
      await ref.read(deleteOfferProvider)(offer.id);
      // La page disparaît du fil une fois l'offre supprimée.
      if (context.mounted) PsToast.success(context, l10n.offerDeleted);
    }

    void options() =>
        showImmersiveOptions(context, mine: mine, onDelete: deleteOffer);

    return ImmersiveFrame(
      media: GestureDetector(
        onTap: () => context.push(AppRoutes.offerPath(offer.id)),
        onLongPress: options,
        child: ImmersiveMedia(
          id: offer.id,
          bytes: offer.photos.isEmpty ? null : offer.photos.first,
        ),
      ),
      rail: _rail(
        context,
        onLike: null,
        saved: saved,
        onSave: () => toggleFavorite(context, ref, item),
        onShare: () => showShareSheet(
          context,
          path: AppRoutes.offerPath(offer.id),
          item: item,
        ),
      ),
      caption: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          ImmersiveWhyPill(onTap: options),
          ImmersiveAuthor(
            avatar: FeedAvatar(name: offer.shopName, size: 38),
            name: offer.shopName,
            showFollow: !mine,
            onOpen: () => context.push(AppRoutes.shopPath(offer.shopId)),
            onFollow: () => showComingSoon(context),
            onMore: options,
          ),
          ImmersiveOfferCard(offer: offer),
        ],
      ),
    );
  }
}
