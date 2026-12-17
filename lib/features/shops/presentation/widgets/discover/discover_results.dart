import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/shops/data/discover_filter.dart';
import 'package:playshop_app/features/shops/data/discover_providers.dart';
import 'package:playshop_app/features/shops/presentation/widgets/discover/discover_offer_tile.dart';
import 'package:playshop_app/features/shops/presentation/widgets/discover/discover_result_row.dart';
import 'package:playshop_app/app/theme/ps_assets.dart';
import 'package:playshop_app/app/theme/ps_text.dart';

/// Résultats : chargement, erreur, vide, grille (10) ou liste filtrée (33).
class DiscoverResults extends ConsumerWidget {
  const DiscoverResults({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final query = ref.watch(discoverQueryProvider);
    final filter = ref.watch(discoverFilterProvider);
    final searching = query.isActive || filter.isActive;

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
          data: (all) {
            final offers = filter.apply(all);
            // Ids des résultats affichés : on glisse de l'un à l'autre.
            final ids = [for (final o in offers) o.id];
            void open(Offer o) =>
                context.push(AppRoutes.offerPath(o.id), extra: ids);
            if (offers.isEmpty) {
              return SliverToBoxAdapter(
                child: _Empty(
                  title: searching
                      ? l10n.discoverNoResultsTitle
                      : l10n.discoverEmptyTitle,
                  body: searching
                      ? l10n.discoverNoResultsBody
                      : l10n.discoverEmptyBody,
                ),
              );
            }
            if (searching) {
              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          l10n.discoverResultsCount(offers.length),
                          style: PsText.secondary.copyWith(
                            color: context.ps.textSecondary,
                          ),
                        ),
                      ),
                    ),
                    SliverList.separated(
                      itemCount: offers.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, i) => DiscoverResultRow(
                        key: ValueKey(offers[i].id),
                        offer: offers[i],
                        index: i,
                        onTap: () => open(offers[i]),
                      ),
                    ),
                  ],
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
                  childAspectRatio: .72,
                ),
                delegate: SliverChildBuilderDelegate(
                  (_, i) => DiscoverOfferTile(
                    key: ValueKey(offers[i].id),
                    offer: offers[i],
                    index: i,
                    onTap: () => open(offers[i]),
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
          Image.asset(
            PsAssets.emptySearch,
            width: 132,
            excludeFromSemantics: true,
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: PsText.section.copyWith(color: context.ps.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            textAlign: TextAlign.center,
            style: PsText.secondary.copyWith(color: context.ps.textSecondary),
          ),
        ],
      ),
    );
  }
}
