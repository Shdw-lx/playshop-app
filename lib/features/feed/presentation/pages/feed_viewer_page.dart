import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_pager.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_tabs.dart';

/// Le fil en plein écran, à partir de la carte touchée. Le retour ramène à la grille.
class FeedViewerPage extends ConsumerWidget {
  const FeedViewerPage({super.key, this.initialId});

  final String? initialId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final feed = ref.watch(feedControllerProvider);
    final controller = ref.read(feedControllerProvider.notifier);

    Widget message(String text) => Center(
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, color: Colors.white),
      ),
    );

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          feed.when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => message(l10n.feedErrorTitle),
            data: (list) => list.isEmpty
                ? message(l10n.feedEmptyTitle)
                : ImmersivePager(
                    posts: list,
                    initialId: initialId,
                    onLike: controller.toggleLike,
                    onRemove: controller.remove,
                    onNearEnd: controller.loadMore,
                  ),
          ),
          Builder(
            builder: (context) {
              final safe = MediaQuery.viewPaddingOf(context).top;
              return Padding(
                padding: EdgeInsets.only(top: (safe < 44.0 ? 44.0 : safe) + 8),
                child: const Align(
                  alignment: Alignment.topCenter,
                  child: FeedTabs(maxWidth: 270),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
