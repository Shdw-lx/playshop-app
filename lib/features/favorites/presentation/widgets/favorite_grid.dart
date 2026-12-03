import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/favorites/data/favorite_posts_controller.dart';
import 'package:playshop_app/features/favorites/domain/favorite_ref.dart';
import 'package:playshop_app/features/favorites/presentation/widgets/favorite_tile.dart';
import 'package:playshop_app/features/feed/domain/post.dart';

/// Grille de favoris. [keys] : clés « offer:1 » / « post:2 », dans l'ordre voulu.
/// Un élément supprimé depuis est ignoré. Appui long : [onLongPress].
class FavoriteGrid extends ConsumerWidget {
  const FavoriteGrid({
    super.key,
    required this.keys,
    required this.emptyText,
    required this.onLongPress,
  });

  final List<String> keys;
  final String emptyText;
  final ValueChanged<String> onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).languageCode;
    final posts = {
      for (final p in ref.watch(favoritePostsProvider).value ?? const <Post>[])
        p.id: p,
    };

    final tiles = <Widget>[];
    for (final key in keys) {
      final sep = key.indexOf(':');
      final kind = key.substring(0, sep);
      final id = key.substring(sep + 1);
      if (kind == FavoriteKind.offer.name) {
        final o = ref.watch(offerProvider(id)).value;
        if (o == null) continue;
        tiles.add(
          FavoriteTile(
            key: ValueKey(key),
            seed: o.id,
            url: o.photoUrls.firstOrNull,
            title: o.name,
            subtitle: o.priceLabel(locale),
            onTap: () => context.push(AppRoutes.offerPath(o.id)),
            onLongPress: () => onLongPress(key),
          ),
        );
      } else {
        final p = posts[id];
        if (p == null) continue;
        tiles.add(
          FavoriteTile(
            key: ValueKey(key),
            seed: p.id,
            url: p.imageUrls.firstOrNull,
            title: p.text.isEmpty ? p.authorName : p.text,
            onTap: () =>
                context.push(AppRoutes.favoritesViewerPath(start: p.id)),
            onLongPress: () => onLongPress(key),
          ),
        );
      }
    }

    if (tiles.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Text(
            emptyText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14.5,
              height: 1.45,
              color: PsBrand.bodyText,
            ),
          ),
        ),
      );
    }
    return GridView.count(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: .78,
      children: tiles,
    );
  }
}
