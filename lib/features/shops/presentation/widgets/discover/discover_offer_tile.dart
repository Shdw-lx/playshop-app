import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/shared/utils/format_price.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Carte d'une offre : photo, nom et prix en FCFA.
class DiscoverOfferTile extends StatelessWidget {
  const DiscoverOfferTile({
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
    final price = formatFcfa(offer.priceFcfa, locale: locale);

    return Semantics(
      button: true,
      label: '${offer.name}, $price',
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          child: PsMediaFrame(
            gradient: gradients[index % gradients.length],
            imageBytes: offer.photos.isEmpty ? null : offer.photos.first,
            radius: 0,
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: const Alignment(0, .1),
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: .72),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 12,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        price,
                        style: const TextStyle(
                          fontSize: 13.5,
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
