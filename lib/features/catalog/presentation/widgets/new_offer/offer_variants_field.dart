import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/catalog/domain/offer_taxonomy.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/new_offer/offer_pick_field.dart';
import 'package:playshop_app/features/catalog/presentation/widgets/new_offer/offer_pick_sheets.dart';

/// Tailles (produit) ou portions (gastronomie). Le texte est une liste
/// séparée par des virgules, comme avant.
class OfferVariantsField extends StatelessWidget {
  const OfferVariantsField({
    super.key,
    required this.kind,
    required this.controller,
  });

  final OfferKind kind;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final food = kind == OfferKind.gastronomy;
    return OfferPickField(
      label: food ? l10n.newOfferPortionsLabel : l10n.newOfferSizesLabel,
      hint: food ? l10n.newOfferPortionsHint : l10n.newOfferSizesHint,
      controller: controller,
      onTap: () async {
        final current = [
          for (final s in controller.text.split(','))
            if (s.trim().isNotEmpty) s.trim(),
        ];
        final v = await showOfferSizesSheet(
          context,
          title: food ? l10n.offerPortionsTitle : l10n.offerSizesTitle,
          current: current,
          groups: food
              ? [
                  (
                    l10n.offerPortionsTitle,
                    [
                      l10n.offerPortionSmall,
                      l10n.offerPortionMedium,
                      l10n.offerPortionLarge,
                      l10n.offerPortionFamily,
                    ],
                  ),
                ]
              : [
                  (l10n.offerSizesClothes, clothingSizes),
                  (l10n.offerSizesShoes, shoeSizes),
                  (l10n.offerSizesKidsShoes, kidsShoeSizes),
                  (l10n.offerSizesOther, [l10n.offerSizesOne]),
                ],
        );
        if (v != null) controller.text = v.join(', ');
      },
    );
  }
}
