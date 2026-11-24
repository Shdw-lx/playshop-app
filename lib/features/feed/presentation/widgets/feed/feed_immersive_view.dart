import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_empty.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_pager.dart';

/// Fil en plein écran (le défilement vit dans `ImmersivePager`).
class FeedImmersiveView extends ConsumerWidget {
  const FeedImmersiveView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final top = MediaQuery.paddingOf(context).top + 80;

    Widget message(String title, String body) => Center(
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, top, 16, 0),
        child: FeedEmpty(title: title, body: body),
      ),
    );

    return ref
        .watch(feedControllerProvider)
        .when(
          // Après un j'aime, on garde la vue affichée au lieu de la refaire.
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => message(l10n.feedErrorTitle, l10n.feedErrorBody),
          data: (items) {
            if (items.isEmpty) {
              return message(l10n.feedEmptyTitle, l10n.feedEmptyBody);
            }
            final controller = ref.read(feedControllerProvider.notifier);
            return ImmersivePager(
              posts: items,
              onLike: controller.toggleLike,
              onRemove: controller.remove,
              onNearEnd: controller.loadMore,
            );
          },
        );
  }
}
