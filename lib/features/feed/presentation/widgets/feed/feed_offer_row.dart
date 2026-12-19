import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/domain/feed_rows.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_tile_badges.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/media_ratio.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Une offre annoncée, sur toute la largeur de la grille (maquette F2).
/// La hauteur de l'image suit le format de la photo.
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
    final image = post.imageUrls.firstOrNull ?? product.thumbnailUrl;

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
                MediaRatio(
                  url: image,
                  minRatio: .8,
                  maxRatio: 1.6,
                  builder: (_, ratio) => AspectRatio(
                    aspectRatio: ratio,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          PsMediaFrame(
                            gradient: PsBrand.fallbackMedia,
                            imageUrl: image,
                            radius: 0,
                          ),
                          if (isNewPost(post))
                            const Positioned(
                              top: 8,
                              left: 8,
                              child: NewBadge(),
                            ),
                        ],
                      ),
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
