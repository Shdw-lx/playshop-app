import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_round_button.dart';

/// En-tête du carrousel (P2) : retour, titre et compteur « n / max ».
class CarouselHeader extends StatelessWidget {
  const CarouselHeader({
    super.key,
    required this.count,
    required this.max,
    required this.onBack,
  });

  final int count;
  final int max;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          PsRoundButton(
            icon: Icons.chevron_left_rounded,
            label: l10n.actionGoBack,
            onPressed: onBack,
          ),
          Expanded(
            child: Text(
              l10n.carouselTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: PsColors.textPrimary,
              ),
            ),
          ),
          Container(
            width: 74,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: PsColors.surfaceGlass,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: PsColors.white10),
            ),
            child: Text(
              '$count / $max',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: PsColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
