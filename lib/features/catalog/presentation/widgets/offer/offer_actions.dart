import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';
import 'package:playshop_app/shared/widgets/ps_ticket_button.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Bas de la carte : bouton ticket « Acheter · prix » et « Message » (icône).
class OfferActions extends StatelessWidget {
  const OfferActions({
    super.key,
    required this.verb,
    required this.price,
    required this.onMessage,
    required this.onBuy,
  });

  final String verb;
  final String price;
  final VoidCallback? onMessage;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: PsTicketButton(label: verb, trailing: price, onPressed: onBuy),
        ),
        if (onMessage != null)
          Semantics(
            button: true,
            label: l10n.offerMessage,
            excludeSemantics: true,
            child: Material(
              color: PsColors.surfaceRaisedGlass,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: const BorderSide(color: PsColors.white10),
              ),
              child: InkWell(
                customBorder: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                onTap: onMessage,
                child: const SizedBox(
                  width: 44,
                  height: 52,
                  child: Center(
                    child: PsIcon(PsIconName.chat, size: 24, outlined: true),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
