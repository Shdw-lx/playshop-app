import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_empty.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/post_card.dart';

/// Fil : publications (chargement, erreur, vide, données, page suivante).
class FeedPostsSliver extends ConsumerWidget {
  const FeedPostsSliver({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return ref
        .watch(feedControllerProvider)
        .when(
          skipLoadingOnReload: true,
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
          data: (posts) {
            if (posts.isEmpty) {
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
                itemCount: posts.length,
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (_, i) {
                  // Dernière carte affichée : on prépare la page suivante.
                  if (i == posts.length - 1) {
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) =>
                          ref.read(feedControllerProvider.notifier).loadMore(),
                    );
                  }
                  return PostCard(
                    key: ValueKey('post-${posts[i].id}'),
                    post: posts[i],
                  );
                },
              ),
            );
          },
        );
  }
}
