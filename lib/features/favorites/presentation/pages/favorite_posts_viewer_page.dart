import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/features/favorites/data/favorite_posts_controller.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_back_button.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_pager.dart';

/// Mes publications gardées, en plein écran, à partir de celle touchée.
class FavoritePostsViewerPage extends ConsumerWidget {
  const FavoritePostsViewerPage({super.key, this.initialId});

  final String? initialId;

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.favorites);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final posts = ref.watch(favoritePostsProvider);
    final controller = ref.read(favoritePostsProvider.notifier);

    Widget message(String text, {bool retry = false}) => Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: const TextStyle(fontSize: 16, color: Colors.white)),
          if (retry)
            TextButton(
              onPressed: () => ref.invalidate(favoritePostsProvider),
              child: Text(l10n.actionRetry),
            ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          posts.when(
            skipLoadingOnReload: true,
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => message(l10n.feedErrorTitle, retry: true),
            data: (list) => list.isEmpty
                ? message(l10n.favoritesEmpty)
                : ImmersivePager(
                    posts: list,
                    initialId: initialId,
                    onLike: controller.toggleLike,
                    onRemove: controller.remove,
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: SizedBox(
                height: 44,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: ImmersiveBackButton(
                      onPressed: () => _close(context),
                    ),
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
