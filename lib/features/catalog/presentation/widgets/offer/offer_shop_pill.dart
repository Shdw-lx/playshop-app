import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Pastille de la boutique en haut de la fiche : touche-la pour ouvrir la
/// vitrine.
class OfferShopPill extends ConsumerWidget {
  const OfferShopPill({super.key, required this.offer});

  final Offer offer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;
    final shop = ref.watch(shopProvider(offer.shopId)).value;
    final kindLabel = switch (shop?.kind) {
      ShopKind.products => l10n.shopKindProducts,
      ShopKind.services => l10n.shopKindServices,
      ShopKind.mixed => l10n.shopKindMixed,
      null => null,
    };
    final city = offer.shopCity;
    final subtitle = [
      ?kindLabel,
      if (city != null && city.isNotEmpty) city,
    ].join(' · ');

    return Semantics(
      button: true,
      label: subtitle.isEmpty ? offer.shopName : '${offer.shopName}, $subtitle',
      excludeSemantics: true,
      child: Material(
        color: const Color(0x8C1A1A22),
        shape: const StadiumBorder(side: BorderSide(color: Color(0x1AFFFFFF))),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => context.push(AppRoutes.shopPath(offer.shopId)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: PsBrand.vivid,
                  ),
                  child: const Center(
                    child: PsIcon(PsIconName.store, size: 18),
                  ),
                ),
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 200),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          offer.shopName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: PsText.bodyStrong.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary,
                          ),
                        ),
                        if (subtitle.isNotEmpty)
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: PsText.caption.copyWith(
                              fontSize: 10,
                              color: p.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
