import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/shared/widgets/ps_glass_card.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Une offre en ligne : miniature, nom, boutique, prix ambre à droite.
class DiscoverResultRow extends StatelessWidget {
  const DiscoverResultRow({
    super.key,
    required this.offer,
    required this.index,
    required this.onTap,
  });

  final Offer offer;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    final locale = Localizations.localeOf(context).languageCode;
    final gradients = PsBrand.mediaGradients;
    final price = offer.priceLabel(locale);

    return Semantics(
      button: true,
      label: '${offer.name}, ${offer.shopName}, $price',
      excludeSemantics: true,
      child: PsGlassCard(
        radius: 24,
        padding: const EdgeInsets.all(7),
        onTap: onTap,
        child: Row(
          spacing: 12,
          children: [
            SizedBox(
              width: 56,
              height: 56,
              child: PsMediaFrame(
                gradient: gradients[index % gradients.length],
                imageUrl: offer.photoUrls.firstOrNull,
                radius: 18,
                child: const SizedBox.shrink(),
              ),
            ),
            Expanded(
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
                    offer.shopName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PsText.caption.copyWith(color: p.textSecondary),
                  ),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 110),
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  price,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: PsText.caption.copyWith(
                    fontWeight: FontWeight.w700,
                    color: p.warm,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
