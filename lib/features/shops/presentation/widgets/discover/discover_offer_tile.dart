import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/favorites/data/favorite_providers.dart';
import 'package:playshop_app/features/favorites/domain/favorite_ref.dart';
import 'package:playshop_app/features/favorites/presentation/widgets/favorite_actions.dart';
import 'package:playshop_app/shared/widgets/ps_badge.dart';
import 'package:playshop_app/shared/widgets/ps_glass_card.dart';
import 'package:playshop_app/shared/widgets/ps_heart_button.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Carte d'une offre : photo dans un cadre de verre, badge « Nouveau »
/// (moins de 7 jours), cœur de favori, nom, prix, boutique.
class DiscoverOfferTile extends ConsumerWidget {
  const DiscoverOfferTile({
    super.key,
    required this.offer,
    required this.index,
    required this.onTap,
  });

  final Offer offer;
  final int index;
  final VoidCallback onTap;

  static bool _isNew(Offer offer) =>
      DateTime.now().difference(offer.createdAt) < const Duration(days: 7);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.ps;
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final gradients = PsBrand.mediaGradients;
    final price = offer.priceLabel(locale);
    final item = FavoriteRef.offer(offer.id);
    final favorite = ref.watch(isFavoriteProvider(item.key));
    final isNew = _isNew(offer);

    return Stack(
      children: [
        Semantics(
          button: true,
          label: [
            offer.name,
            price,
            offer.shopName,
            if (isNew) l10n.offerNewBadge,
          ].join(', '),
          excludeSemantics: true,
          child: PsGlassCard(
            radius: PsGlass.radiusTile,
            padding: const EdgeInsets.all(8),
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: PsMediaFrame(
                    gradient: gradients[index % gradients.length],
                    imageUrl: offer.photoUrls.firstOrNull,
                    radius: 18,
                    child: const SizedBox.expand(),
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PsText.bodyStrong.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: p.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        price,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PsText.price.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: p.warm,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        offer.shopName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PsText.caption.copyWith(color: p.textSecondary),
                      ),
                      const SizedBox(height: 4),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (isNew)
          Positioned(top: 16, left: 16, child: PsBadge(l10n.offerNewBadge)),
        Positioned(
          top: 11,
          right: 11,
          child: PsHeartButton(
            active: favorite,
            label: favorite ? l10n.favoriteRemoveLabel : l10n.favoriteAddLabel,
            onTap: () => toggleFavorite(context, ref, item),
          ),
        ),
      ],
    );
  }
}
