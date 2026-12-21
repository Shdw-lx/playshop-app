import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// L'offre annoncée par une publication : miniature, nom, prix, bouton
/// (maquettes I1 à I4).
class PostProductStrip extends StatelessWidget {
  const PostProductStrip({
    super.key,
    required this.product,
    this.shopName,
    this.shopLogo,
  });

  final PostProduct product;
  final String? shopName;
  final Widget? shopLogo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;
    final locale = Localizations.localeOf(context).languageCode;
    final price = product.priceLabel(locale);

    return Semantics(
      button: true,
      label: '${product.name}, $price, ${l10n.feedOfferView}',
      excludeSemantics: true,
      child: Material(
        color: PsColors.surfaceGlassSolid,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: const BorderSide(color: PsColors.white14),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(AppRoutes.offerPath(product.id)),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              spacing: 12,
              children: [
                SizedBox(
                  width: 60,
                  height: 60,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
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
                    mainAxisSize: MainAxisSize.min,
                    spacing: 2,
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
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: p.warm,
                        ),
                      ),
                      if (shopLogo != null && shopName != null)
                        Row(
                          spacing: 6,
                          children: [
                            shopLogo!,
                            Flexible(
                              child: Text(
                                shopName!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: PsText.caption.copyWith(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: p.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                      colors: [PsColors.accent, PsColors.accentBlue],
                    ),
                  ),
                  child: Text(
                    l10n.feedOfferView,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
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
