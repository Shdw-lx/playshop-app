import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// « Retrait en boutique » : on inspecte l'article sur place avant de payer.
class OfferPickupNote extends StatelessWidget {
  const OfferPickupNote({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PsBrand.fieldFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PsBrand.fieldBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PsIcon(PsIconName.marketBag, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.offerPickupTitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.offerPickupBody,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: PsBrand.bodyText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
