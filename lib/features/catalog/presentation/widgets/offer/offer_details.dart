import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/offer/offer_size_picker.dart';

/// Carte de verre de la fiche : nom, prix, taille, description, puis
/// [actions] (bouton « Acheter » et « Message »).
class OfferDetails extends StatelessWidget {
  const OfferDetails({
    super.key,
    required this.offer,
    required this.size,
    required this.onSize,
    required this.actions,
  });

  final Offer offer;
  final String? size;
  final ValueChanged<String> onSize;
  final Widget actions;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final p = context.ps;
    final description = offer.description;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        // Un peu plus transparent que la maquette (.55) pour compenser la
        // saturation du fond qu'on n'a pas : baisse/monte 0x73 si besoin.
        color: const Color(0x731A1A22),
        // Reflet léger en haut, comme le « inset 0 1px » de la maquette.
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x14FFFFFF), Color(0x00FFFFFF)],
          stops: [0, .45],
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: const Color(0x1AFFFFFF)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 28,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    offer.name,
                    style: PsText.title.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                    ),
                  ),
                ),
              ),
              Text(
                offer.priceLabel(locale),
                style: PsText.price.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: p.warm,
                ),
              ),
            ],
          ),
          if (offer.sizes.isNotEmpty) ...[
            const SizedBox(height: 14),
            OfferSizePicker(
              sizes: offer.sizes,
              selected: size,
              onChanged: onSize,
            ),
          ],
          if (description != null && description.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: PsText.body.copyWith(
                fontSize: 12,
                color: const Color(0xFFCBD5E1),
              ),
            ),
          ],
          const SizedBox(height: 20),
          actions,
        ],
      ),
    );
  }
}
