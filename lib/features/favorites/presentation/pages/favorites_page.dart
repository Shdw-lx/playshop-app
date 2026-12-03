import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/favorites/data/collections_controller.dart';
import 'package:playshop_app/features/favorites/data/favorite_posts_controller.dart';
import 'package:playshop_app/features/favorites/data/favorite_providers.dart';
import 'package:playshop_app/features/favorites/domain/favorite_ref.dart';
import 'package:playshop_app/features/favorites/presentation/widgets/collection_card.dart';
import 'package:playshop_app/features/favorites/presentation/widgets/collection_dialogs.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/shared/widgets/ps_back_button.dart';
import 'package:playshop_app/shared/widgets/ps_filter_chip.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';

/// Maquette 75 : mes favoris, rangés en collections (privées).
class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  void _close(BuildContext context) =>
      context.canPop() ? context.pop() : context.go(AppRoutes.profile);

  /// Photo du premier élément, pour la couverture d'une collection.
  String? _cover(WidgetRef ref, String? key) {
    if (key == null) return null;
    final sep = key.indexOf(':');
    final kind = key.substring(0, sep);
    final id = key.substring(sep + 1);
    if (kind == FavoriteKind.offer.name) {
      return ref.watch(offerProvider(id)).value?.photoUrls.firstOrNull;
    }
    final posts = ref.watch(favoritePostsProvider).value ?? const <Post>[];
    return posts.where((p) => p.id == id).firstOrNull?.imageUrls.firstOrNull;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final favorites = ref.watch(favoritesProvider);
    final collections = ref.watch(collectionsProvider);
    final all = favorites.toList().reversed.toList();

    final cards = <Widget>[
      CollectionCard(
        seed: 'all',
        title: l10n.favoritesAllTitle,
        count: l10n.favoritesItemCount(all.length),
        coverUrl: _cover(ref, all.firstOrNull),
        onTap: () => context.push(AppRoutes.collectionPath('all')),
      ),
      for (final c in collections)
        Builder(
          builder: (_) {
            // Les favoris retirés entre-temps ne comptent plus.
            final keys = [
              for (final k in c.keys.reversed)
                if (favorites.contains(k)) k,
            ];
            return CollectionCard(
              seed: c.id,
              title: c.name,
              count: l10n.favoritesItemCount(keys.length),
              coverUrl: _cover(ref, keys.firstOrNull),
              onTap: () => context.push(AppRoutes.collectionPath(c.id)),
            );
          },
        ),
      NewCollectionCard(
        label: l10n.favoritesNewCollection,
        onTap: () async {
          final name = await askCollectionName(context);
          if (name != null) {
            await ref.read(collectionsProvider.notifier).create(name);
          }
        },
      ),
    ];

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: PsGlowBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                    child: Row(
                      spacing: 8,
                      children: [
                        PsBackButton(
                          label: l10n.actionGoBack,
                          circled: true,
                          onPressed: () => _close(context),
                        ),
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.favoritesTitle,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: PsFilterChip(
                        label: l10n.favoritesPrivate,
                        selected: true,
                        onTap: () {},
                      ),
                    ),
                  ),
                  Expanded(
                    child: GridView.count(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: .95,
                      children: cards,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                    child: Text(
                      l10n.collectionsFootnote,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: PsBrand.bodyText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
