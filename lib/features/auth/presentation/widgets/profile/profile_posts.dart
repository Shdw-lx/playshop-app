import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_post_tile.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';

/// Slivers de la grille « Publications » (chargement / vide / erreur / données).
/// Les publications viennent du fil de l'utilisateur.
class ProfilePostsSlivers extends ConsumerWidget {
  const ProfilePostsSlivers({
    super.key,
    required this.onPostTap,
    required this.onRetry,
  });
  final VoidCallback onPostTap;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posts = ref.watch(feedControllerProvider);
    Widget grid(int count, Widget Function(int) itemBuilder) => SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (_, index) => itemBuilder(index),
          childCount: count,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.75,
        ),
      ),
    );

    return posts.when(
      loading: () =>
          grid(6, (i) => ProfilePostTile(index: i, onTap: onPostTap)),
      error: (_, _) => SliverToBoxAdapter(
        child: ProfileErrorView(
          compact: true,
          onRetry: () {
            ref.invalidate(feedControllerProvider);
            onRetry();
          },
        ),
      ),
      data: (list) => list.isEmpty
          ? const SliverToBoxAdapter(child: _EmptyPosts())
          : grid(
              list.length,
              (i) => ProfilePostTile(
                key: ValueKey(list[i].id),
                index: i,
                post: list[i],
                onTap: onPostTap,
              ),
            ),
    );
  }
}

class _EmptyPosts extends StatelessWidget {
  const _EmptyPosts();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(40, 36, 40, 0),
      child: Column(
        children: [
          const Icon(
            Icons.photo_library_outlined,
            size: 44,
            color: PsBrand.fieldHint,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.profileEmptyPosts,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, color: PsBrand.bodyText),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 200,
            child: PsGradientButton(
              label: l10n.profileEmptyPostsCta,
              onPressed: () => context.push(AppRoutes.create),
              expanded: true,
              gradient: PsBrand.vivid,
              pill: true,
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileErrorView extends StatelessWidget {
  const ProfileErrorView({
    super.key,
    required this.onRetry,
    this.compact = false,
  });
  final VoidCallback onRetry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final body = Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.authErrorGeneric,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, color: PsBrand.bodyText),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 200,
            child: PsGradientButton(
              label: l10n.actionRetry,
              onPressed: onRetry,
              expanded: true,
              gradient: PsBrand.vivid,
              pill: true,
            ),
          ),
        ],
      ),
    );
    return compact ? body : Center(child: body);
  }
}
