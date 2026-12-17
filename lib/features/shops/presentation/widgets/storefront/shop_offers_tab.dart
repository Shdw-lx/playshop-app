import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/shops/presentation/widgets/discover/discover_offer_tile.dart';
import 'package:playshop_app/features/shops/presentation/widgets/storefront/shop_tab_bodies.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Offres affichées dans la vitrine (les archivées n'y figurent pas).
bool isShownInShop(Offer o) => o.status != OfferStatus.archived;

/// Onglet « Produits » (produits et gastronomie) ou « Services ».
class ShopOffersTab extends ConsumerWidget {
  const ShopOffersTab({
    super.key,
    required this.shopId,
    required this.services,
  });

  final String shopId;
  final bool services;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return ref
        .watch(shopOffersProvider(shopId))
        .when(
          skipLoadingOnReload: true,
          loading: () => const Padding(
            padding: EdgeInsets.only(top: 48),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => Column(
            children: [
              ShopEmptyTab(
                icon: PsIconName.package,
                message: l10n.feedErrorTitle,
              ),
              TextButton(
                onPressed: () => ref.invalidate(shopOffersProvider(shopId)),
                child: Text(l10n.actionRetry),
              ),
            ],
          ),
          data: (all) {
            final offers = [
              for (final o in all)
                if (isShownInShop(o) &&
                    (services
                        ? o.kind == OfferKind.service
                        : o.kind != OfferKind.service))
                  o,
            ];
            if (offers.isEmpty) {
              return ShopEmptyTab(
                icon: services ? PsIconName.briefcase : PsIconName.package,
                message: services
                    ? l10n.shopEmptyServices
                    : l10n.shopEmptyProducts,
              );
            }
            final ids = [for (final o in offers) o.id];
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 14),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 240,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: .78,
              ),
              itemCount: offers.length,
              itemBuilder: (_, i) => DiscoverOfferTile(
                key: ValueKey(offers[i].id),
                offer: offers[i],
                index: i,
                onTap: () =>
                    context.push(AppRoutes.offerPath(offers[i].id), extra: ids),
              ),
            );
          },
        );
  }
}
