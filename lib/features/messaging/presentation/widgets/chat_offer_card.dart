import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/messaging/domain/messaging.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// L'offre dont on parle, en haut de la conversation (maquette 17).
class ChatOfferCard extends StatelessWidget {
  const ChatOfferCard({super.key, required this.offer});

  final MessageOffer offer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final price = offer.priceLabel(locale);

    return Semantics(
      button: true,
      label: '${offer.name}, $price, ${l10n.chatOfferView}',
      excludeSemantics: true,
      child: Material(
        color: const Color(0xEB1B1240),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0x663B2A8C)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(AppRoutes.offerPath(offer.id)),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              spacing: 12,
              children: [
                SizedBox(
                  width: 48,
                  height: 48,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: PsMediaFrame(
                      gradient: PsBrand.fallbackMedia,
                      imageUrl: offer.thumbnailUrl,
                      radius: 0,
                    ),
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
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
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
                Text(
                  l10n.chatOfferView,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: PsBrand.link,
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
