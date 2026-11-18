import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/feed/data/feed_items_provider.dart';
import 'package:playshop_app/features/feed/domain/feed_item.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_empty.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_offer_card.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/post_card.dart';

/// Fil : publications et offres (chargement, erreur, vide, données).
class FeedPostsSliver extends ConsumerWidget {
  const FeedPostsSliver({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return ref
        .watch(feedItemsProvider)
        .when(
          loading: () => const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: 48),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (_, _) => SliverToBoxAdapter(
            child: FeedEmpty(
              title: l10n.feedErrorTitle,
              body: l10n.feedErrorBody,
            ),
          ),
          data: (items) {
            if (items.isEmpty) {
              return SliverToBoxAdapter(
                child: FeedEmpty(
                  title: l10n.feedEmptyTitle,
                  body: l10n.feedEmptyBody,
                ),
              );
            }
            return SliverPadding(
              padding: const EdgeInsets.only(top: 14),
              sliver: SliverList.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (_, i) => switch (items[i]) {
                  PostItem(:final post) => PostCard(
                    key: ValueKey('post-${post.id}'),
                    post: post,
                  ),
                  OfferItem(:final offer) => FeedOfferCard(
                    key: ValueKey('offer-${offer.id}'),
                    offer: offer,
                  ),
                },
              ),
            );
          },
        );
  }
}
