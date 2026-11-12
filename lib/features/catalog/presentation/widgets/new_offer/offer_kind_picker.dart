import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';

String offerKindLabel(OfferKind k, AppLocalizations l10n) => switch (k) {
  OfferKind.product => l10n.offerKindProducts,
  OfferKind.service => l10n.offerKindServices,
  OfferKind.gastronomy => l10n.offerKindGastronomy,
};

/// Choix du type d'offre : Produits / Services / Gastronomie.
class OfferKindPicker extends StatelessWidget {
  const OfferKindPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final OfferKind selected;
  final ValueChanged<OfferKind> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        for (final kind in OfferKind.values)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                right: kind == OfferKind.values.last ? 0 : 8,
              ),
              child: Semantics(
                button: true,
                selected: kind == selected,
                label: offerKindLabel(kind, l10n),
                excludeSemantics: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onChanged(kind),
                  child: AnimatedContainer(
                    duration: PsDurations.panel,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: kind == selected ? PsBrand.vivid : null,
                      color: kind == selected ? null : PsBrand.fieldFill,
                      border: kind == selected
                          ? null
                          : Border.all(color: PsBrand.fieldBorder),
                    ),
                    child: Text(
                      offerKindLabel(kind, l10n),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: kind == selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
