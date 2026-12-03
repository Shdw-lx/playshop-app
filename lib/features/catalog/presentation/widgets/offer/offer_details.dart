import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_pickup_note.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_quantity_picker.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_shop_card.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_size_picker.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';

/// Carte du bas de la fiche : nom, prix, boutique, taille, retrait.
/// [header] s'affiche tout en haut (miniatures), [footer] tout en bas
/// (autres articles de la boutique).
class OfferDetails extends ConsumerWidget {
  const OfferDetails({
    super.key,
    required this.offer,
    required this.size,
    required this.onSize,
    required this.quantity,
    required this.onQuantity,
    this.minHeight = 0,
    this.header,
    this.footer,
    this.flat = false,
  });

  final Offer offer;
  final String? size;
  final ValueChanged<String> onSize;
  final double minHeight;
  final int quantity;
  final ValueChanged<int> onQuantity;
  final Widget? header;
  final Widget? footer;

  /// Sans fond ni coins arrondis (colonne de droite sur grand écran).
  final bool flat;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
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

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: minHeight),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
      decoration: flat
          ? null
          : const BoxDecoration(
              gradient: PsBrand.cardFill,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(top: BorderSide(color: PsBrand.fieldBorder)),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ?header,
          Semantics(
            header: true,
            child: Text(
              offer.name,
              style: const TextStyle(
                fontSize: 24,
                height: 1.2,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          if (offer.category != null) ...[
            const SizedBox(height: 4),
            Text(
              offer.category!,
              style: const TextStyle(fontSize: 13.5, color: PsBrand.fieldHint),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            offer.priceLabel(locale),
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: PsBrand.amber,
            ),
          ),
          const SizedBox(height: 16),
          OfferShopCard(
            name: offer.shopName,
            subtitle: subtitle,
            onTap: () => context.push(AppRoutes.shopPath(offer.shopId)),
          ),
          if (offer.sizes.isNotEmpty) ...[
            const SizedBox(height: 18),
            OfferSizePicker(
              sizes: offer.sizes,
              selected: size,
              onChanged: onSize,
            ),
          ],
          if (offer.kind != OfferKind.service) ...[
            const SizedBox(height: 14),
            OfferQuantityPicker(quantity: quantity, onChanged: onQuantity),
          ],
          if (offer.kind == OfferKind.product) ...[
            const SizedBox(height: 18),
            const OfferPickupNote(),
          ],
          ?footer,
        ],
      ),
    );
  }
}
