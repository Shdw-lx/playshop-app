import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/shops/data/discover_providers.dart';
import 'package:playshop_app/features/shops/presentation/widgets/discover/discover_offer_tile.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Résultats : chargement, erreur, vide, grille d'offres.
class DiscoverResults extends ConsumerWidget {
  const DiscoverResults({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final query = ref.watch(discoverQueryProvider);

    return ref
        .watch(offersProvider(query))
        .when(
          loading: () => const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(top: 56),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (_, _) => SliverToBoxAdapter(
            child: _Empty(title: l10n.feedErrorTitle, body: l10n.feedErrorBody),
          ),
          data: (offers) {
            if (offers.isEmpty) {
              return SliverToBoxAdapter(
                child: _Empty(
                  title: query.isActive
                      ? l10n.discoverNoResultsTitle
                      : l10n.discoverEmptyTitle,
                  body: query.isActive
                      ? l10n.discoverNoResultsBody
                      : l10n.discoverEmptyBody,
                ),
              );
            }
            return SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 240,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                  childAspectRatio: .78,
                ),
                delegate: SliverChildBuilderDelegate(
                  (_, i) => DiscoverOfferTile(
                    key: ValueKey(offers[i].id),
                    offer: offers[i],
                    index: i,
                    // La fiche produit arrive à l'étape suivante.
                    onTap: () =>
                        context.push(AppRoutes.offerPath(offers[i].id)),
                  ),
                  childCount: offers.length,
                ),
              ),
            );
          },
        );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 48, 32, 0),
      child: Column(
        children: [
          const PsIcon(PsIconName.discover, size: 52, outlined: true),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14.5,
              height: 1.4,
              color: PsBrand.bodyText,
            ),
          ),
        ],
      ),
    );
  }
}
