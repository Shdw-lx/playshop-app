import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/catalog/offer_status_sheet.dart';
import 'package:playshop_app/shared/utils/format_price.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Une ligne du catalogue : photo, nom, prix et état.
class CatalogOfferRow extends StatelessWidget {
  const CatalogOfferRow({super.key, required this.offer, required this.onTap});

  final Offer offer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final price = formatFcfa(offer.priceFcfa, locale: locale);
    final status = offerStatusLabel(offer.status, l10n);
    final archived = offer.status == OfferStatus.archived;
    final statusColor = switch (offer.status) {
      OfferStatus.available => Colors.white,
      OfferStatus.outOfStock => PsBrand.amber,
      OfferStatus.archived => PsBrand.fieldHint,
    };

    return Semantics(
      button: true,
      label: '${offer.name}, $price, $status',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Opacity(
          opacity: archived ? .6 : 1,
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: PsBrand.fieldFill,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: PsBrand.fieldBorder),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: PsMediaFrame(
                    gradient: PsBrand.mediaGradients[0],
                    imageBytes: offer.photos.isEmpty
                        ? null
                        : offer.photos.first,
                    radius: 14,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        price,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: PsBrand.amber,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: PsBrand.fieldBorder),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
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
