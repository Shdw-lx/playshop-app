import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/features/feed/data/post_list_controller.dart';
import 'package:playshop_app/features/feed/domain/post_source.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_pager.dart';
import 'package:playshop_app/shared/widgets/ps_back_button.dart';

/// Les publications d'un profil ou d'une boutique, en plein écran, à partir
/// de celle qu'on a touchée. Le retour ramène à la grille.
class PostsViewerPage extends ConsumerWidget {
  const PostsViewerPage({super.key, required this.source, this.initialId});

  final PostSource source;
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
    final posts = ref.watch(postListProvider(source));
    final controller = ref.read(postListProvider(source).notifier);

    Widget message(String text, {bool retry = false}) => Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: const TextStyle(fontSize: 16, color: Colors.white)),
          if (retry)
            TextButton(
              onPressed: () => ref.invalidate(postListProvider(source)),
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
                ? message(l10n.profileEmptyPostsPublic)
                : ImmersivePager(
                    posts: list,
                    initialId: initialId,
                    onLike: controller.toggleLike,
                    onRemove: controller.remove,
                    onNearEnd: controller.loadMore,
                  ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Align(
                alignment: Alignment.topLeft,
                child: PsBackButton(
                  label: l10n.actionGoBack,
                  circled: true,
                  onPressed: () => _close(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
