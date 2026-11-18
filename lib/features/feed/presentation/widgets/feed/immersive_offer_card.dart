import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_frame.dart';
import 'package:playshop_app/shared/utils/format_price.dart';

/// Carte de l'offre en bas d'une page immersive (maquette 08), sur fond
/// violet : barre d'accent, miniature, nom, prix, retrait, puis l'action.
class ImmersiveOfferCard extends StatelessWidget {
  const ImmersiveOfferCard({super.key, required this.offer});

  final Offer offer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final price = formatFcfa(offer.priceFcfa, locale: locale);
    final note = switch (offer.kind) {
      OfferKind.product => l10n.feedOfferNoteProduct,
      OfferKind.service => l10n.feedOfferNoteService,
      OfferKind.gastronomy => l10n.feedOfferNoteGastronomy,
    };
    final cta = offer.kind == OfferKind.service
        ? l10n.feedOfferReserve
        : l10n.feedOfferView;

    return Semantics(
      button: true,
      label: '${offer.name}, $price, $cta',
      excludeSemantics: true,
      child: Material(
        color: const Color(0xEB1B1240),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0x663B2A8C)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(AppRoutes.offerPath(offer.id)),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(width: 5, color: PsBrand.amber),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      spacing: 12,
                      children: [
                        SizedBox(
                          width: 56,
                          height: 56,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: ImmersiveMedia(
                              id: offer.id,
                              bytes: offer.photos.isEmpty
                                  ? null
                                  : offer.photos.first,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                offer.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: PsBrand.link,
                                ),
                              ),
                              Text(
                                price,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: PsBrand.amber,
                                ),
                              ),
                              Text(
                                note,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const VerticalDivider(
                  width: 1,
                  thickness: 1,
                  indent: 12,
                  endIndent: 12,
                  color: Colors.white30,
                ),
                SizedBox(
                  width: 78,
                  child: Center(
                    child: Text(
                      cta,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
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
