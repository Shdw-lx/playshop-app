import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_pager.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_tabs.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_back_button.dart';

/// Le fil en plein écran, à partir de la carte touchée. Le retour ramène à la grille.
class FeedViewerPage extends ConsumerWidget {
  const FeedViewerPage({super.key, this.initialId});

  final String? initialId;

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.feed);
    }
  }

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
          SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: SizedBox(
                  height: 44,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const FeedTabs(),
                      Positioned(
                        left: 6,
                        child: ImmersiveBackButton(
                          onPressed: () => _close(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
