import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Une offre en ligne : miniature, nom, boutique, prix (maquette 33).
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
    final locale = Localizations.localeOf(context).languageCode;
    final gradients = PsBrand.mediaGradients;
    final price = offer.priceLabel(locale);

    return Semantics(
      button: true,
      label: '${offer.name}, ${offer.shopName}, $price',
      excludeSemantics: true,
      child: Material(
        color: PsBrand.fieldFill,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              spacing: 14,
              children: [
                SizedBox(
                  width: 76,
                  height: 76,
                  child: PsMediaFrame(
                    gradient: gradients[index % gradients.length],
                    imageUrl: offer.photoUrls.firstOrNull,
                    radius: 14,
                    child: const SizedBox.shrink(),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        offer.shopName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: PsBrand.bodyText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        price,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: PsBrand.amber,
                        ),
                      ),
                    ],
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
