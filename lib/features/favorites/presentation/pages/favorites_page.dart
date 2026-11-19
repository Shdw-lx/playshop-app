import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/favorites/data/favorite_providers.dart';
import 'package:playshop_app/features/favorites/domain/favorite_ref.dart';
import 'package:playshop_app/features/favorites/presentation/widgets/favorite_tile.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/shared/utils/format_price.dart';
import 'package:playshop_app/shared/widgets/ps_back_button.dart';
import 'package:playshop_app/shared/widgets/ps_filter_chip.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';

/// Maquette 75 : mes favoris (privés).
class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  void _close(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.profile);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final keys = ref.watch(favoritesProvider);
    final offers = {
      for (final o
          in ref.watch(offersProvider(const OfferQuery())).value ??
              const <Offer>[])
        o.id: o,
    };
    final posts = {
      for (final p in ref.watch(feedControllerProvider).value ?? const <Post>[])
        p.id: p,
    };

    // Le plus récemment gardé d'abord. Un élément supprimé depuis est ignoré.
    final tiles = <Widget>[];
    for (final key in keys.toList().reversed) {
      final sep = key.indexOf(':');
      final kind = key.substring(0, sep);
      final id = key.substring(sep + 1);
      if (kind == FavoriteKind.offer.name) {
        final o = offers[id];
        if (o == null) continue;
        tiles.add(
          FavoriteTile(
            key: ValueKey(key),
            seed: o.id,
            bytes: o.photos.isEmpty ? null : o.photos.first,
            title: o.name,
            subtitle: formatFcfa(o.priceFcfa, locale: locale),
            onTap: () => context.push(AppRoutes.offerPath(o.id)),
          ),
        );
      } else {
        final p = posts[id];
        if (p == null) continue;
        tiles.add(
          FavoriteTile(
            key: ValueKey(key),
            seed: p.id,
            bytes: p.imageBytes,
            title: p.text.isEmpty ? p.authorName : p.text,
            onTap: () => context.push(AppRoutes.postPath(p.id)),
          ),
        );
      }
    }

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
                      children: [
                        PsBackButton(
                          label: l10n.actionGoBack,
                          circled: true,
                          onPressed: () => _close(context),
                        ),
                        const SizedBox(width: 8),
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
                    child: Row(
                      children: [
                        PsFilterChip(
                          label: l10n.favoritesPrivate,
                          selected: true,
                          onTap: () {},
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: tiles.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(28),
                              child: Text(
                                l10n.favoritesEmpty,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  height: 1.45,
                                  color: PsBrand.bodyText,
                                ),
                              ),
                            ),
                          )
                        : GridView.count(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: .78,
                            children: tiles,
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
