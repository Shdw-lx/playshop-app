import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Une offre annoncée, sur toute la largeur de la grille (maquette F2).
class FeedOfferRow extends StatelessWidget {
  const FeedOfferRow({super.key, required this.post, required this.onTap});

  final Post post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    final locale = Localizations.localeOf(context).languageCode;
    final product = post.product!;
    final price = product.priceLabel(locale);

    return Semantics(
      button: true,
      label: '${product.name}, $price, ${post.authorName}',
      excludeSemantics: true,
      child: Material(
        color: PsGlass.fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: const BorderSide(color: PsGlass.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                SizedBox(
                  height: 120,
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: PsMediaFrame(
                      gradient: PsBrand.fallbackMedia,
                      imageUrl: product.thumbnailUrl,
                      radius: 0,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PsText.bodyStrong.copyWith(
                          fontWeight: FontWeight.w700,
                          color: p.textPrimary,
                        ),
                      ),
                      Text(
                        price,
                        style: PsText.price.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: p.warm,
                        ),
                      ),
                      Text(
                        post.authorName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PsText.caption.copyWith(
                          fontSize: 11,
                          color: p.textSecondary,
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
