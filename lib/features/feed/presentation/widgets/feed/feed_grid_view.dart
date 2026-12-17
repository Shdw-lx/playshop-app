import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/feed_rows.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_empty.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_offer_row.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_post_tile.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_visitor_banner.dart';
import 'package:playshop_app/core/responsive/breakpoints.dart';

/// Fil d'accueil : publications deux par ligne, offres seules sur une ligne.
/// Toucher une carte ouvre la visionneuse immersive.
class FeedGridView extends ConsumerWidget {
  const FeedGridView({
    super.key,
    required this.controller,
    required this.showBanner,
    this.onOpen,
    this.header,
  });

  final ScrollController controller;
  final bool showBanner;

  /// Si fourni, remplace l'ouverture plein écran (panneau de droite).
  final ValueChanged<Post>? onOpen;

  /// En-tête (logo, onglets) qui défile avec la grille.
  final Widget? header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    // Sous la barre flottante (60 px) du fil.
    final top = 8.0;

    final custom = onOpen;
    void open(Post p) => custom != null
        ? custom(p)
        : context.push(AppRoutes.feedViewerPath(start: p.id));

    Widget tile(Post p) => FeedPostTile(post: p, onTap: () => open(p));

    // Grand écran : une publication par ligne ; téléphone : deux.
    final single = ScreenSize.of(context).hasTwoPanes;

    Widget row(List<Post> r, List<String> offerIds) {
      if (r.length == 1 && isOfferAnnouncement(r.first)) {
        final post = r.first;
        return FeedOfferRow(
          post: post,
          onTap: () => custom != null
              ? custom(post)
              : context.push(
                  AppRoutes.offerPath(post.product!.id),
                  extra: offerIds,
                ),
        );
      }
      if (single) {
        return Column(spacing: 10, children: [for (final p in r) tile(p)]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Expanded(child: tile(r.first)),
          Expanded(child: r.length > 1 ? tile(r[1]) : const SizedBox.shrink()),
        ],
      );
    }

    Widget status(Widget child) => SliverToBoxAdapter(
      child: Padding(padding: const EdgeInsets.only(top: 40), child: child),
    );

    final body = ref
        .watch(feedControllerProvider)
        .when(
          skipLoadingOnReload: true,
          loading: () =>
              status(const Center(child: CircularProgressIndicator())),
          error: (_, _) => status(
            FeedEmpty(title: l10n.feedErrorTitle, body: l10n.feedErrorBody),
          ),
          data: (posts) {
            if (posts.isEmpty) {
              return status(
                FeedEmpty(title: l10n.feedEmptyTitle, body: l10n.feedEmptyBody),
              );
            }
            final rows = feedRows(posts);
            // Offres annoncées, dans l'ordre du fil : on glisse de l'une à l'autre.
            final offerIds = <String>[
              for (final p in posts)
                if (isOfferAnnouncement(p)) p.product!.id,
            ];
            return SliverList.separated(
              itemCount: rows.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                if (i == rows.length - 1) {
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => ref.read(feedControllerProvider.notifier).loadMore(),
                  );
                }
                return row(rows[i], offerIds);
              },
            );
          },
        );

    return RefreshIndicator(
      edgeOffset: top,
      onRefresh: () async {
        ref.invalidate(feedControllerProvider);
        await ref.read(feedControllerProvider.future);
      },
      child: CustomScrollView(
        controller: controller,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(16, top, 16, 24),
            sliver: SliverMainAxisGroup(
              slivers: [
                if (header != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: header,
                    ),
                  ),
                if (showBanner)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: FeedVisitorBanner(),
                    ),
                  ),
                body,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
