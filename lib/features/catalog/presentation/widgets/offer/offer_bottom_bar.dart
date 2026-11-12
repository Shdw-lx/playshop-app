import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';

/// Boutons du bas : « Message » et « Acheter · prix », dans le prolongement
/// de la carte de détails.
class OfferBottomBar extends StatelessWidget {
  const OfferBottomBar({
    super.key,
    required this.buyLabel,
    required this.onMessage,
    required this.onBuy,
  });

  final String buyLabel;
  final VoidCallback onMessage;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(color: PsBrand.cardFill.colors.last),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Semantics(
                  button: true,
                  label: l10n.offerMessage,
                  excludeSemantics: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: onMessage,
                    child: Container(
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: PsBrand.fieldFill,
                        border: Border.all(color: PsBrand.fieldBorder),
                      ),
                      child: Text(
                        l10n.offerMessage,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: PsGradientButton(
                  label: buyLabel,
                  onPressed: onBuy,
                  expanded: true,
                  gradient: PsBrand.vivid,
                  pill: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
