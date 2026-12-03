import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';
import 'package:playshop_app/shared/widgets/ps_price_tag.dart';

/// Une offre annoncée, sur toute la largeur de la grille.
class FeedOfferRow extends StatelessWidget {
  const FeedOfferRow({super.key, required this.post, required this.onTap});

  final Post post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final product = post.product!;
    final price = product.priceLabel(locale);

    return Semantics(
      button: true,
      label: '${product.name}, $price, ${post.authorName}',
      excludeSemantics: true,
      child: Material(
        color: const Color(0xFF1B1240),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Color(0x593B2A8C)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              spacing: 14,
              children: [
                SizedBox(
                  width: 92,
                  height: 92,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: PsMediaFrame(
                      gradient: PsBrand.fallbackMedia,
                      imageUrl: product.thumbnailUrl,
                      radius: 0,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      Text(
                        post.authorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: PsBrand.bodyText,
                        ),
                      ),
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      PsPriceTag(price, fontSize: 13),
                    ],
                  ),
                ),
                SizedBox(
                  width: 62,
                  child: Text(
                    l10n.feedOfferView,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                      color: PsBrand.link,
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
