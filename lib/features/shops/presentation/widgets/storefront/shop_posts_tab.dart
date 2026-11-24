import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_post_tile.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/shops/presentation/widgets/storefront/shop_tab_bodies.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Onglet « Publications » : publications et annonces d'offres de la boutique.
class ShopPostsTab extends ConsumerWidget {
  const ShopPostsTab({super.key, required this.shopId});

  final String shopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return ref
        .watch(shopPostsProvider(shopId))
        .when(
          skipLoadingOnReload: true,
          loading: () => const Padding(
            padding: EdgeInsets.only(top: 48),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => Column(
            children: [
              ShopEmptyTab(icon: PsIconName.chat, message: l10n.feedErrorTitle),
              TextButton(
                onPressed: () => ref.invalidate(shopPostsProvider(shopId)),
                child: Text(l10n.actionRetry),
              ),
            ],
          ),
          data: (posts) {
            if (posts.isEmpty) {
              return ShopEmptyTab(
                icon: PsIconName.chat,
                message: l10n.profileEmptyPostsPublic,
              );
            }
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 14),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.75,
              ),
              itemCount: posts.length,
              itemBuilder: (_, i) => ProfilePostTile(
                key: ValueKey(posts[i].id),
                index: i,
                post: posts[i],
                onTap: () => context.push(
                  AppRoutes.shopPostsPath(shopId, start: posts[i].id),
                ),
              ),
            );
          },
        );
  }
}
