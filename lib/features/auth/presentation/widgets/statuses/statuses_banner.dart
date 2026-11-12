import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Bandeau « Passez au statut supérieur ! ».
class StatusesBanner extends StatelessWidget {
  const StatusesBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: PsBrand.fieldBorder),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [PsBrand.waveDeep, PsBrand.welcomeBackgroundTop],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.statusesBannerTitle,
                    style: const TextStyle(
                      fontSize: 20,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.statusesBannerBody,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.4,
                    color: PsBrand.bodyText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Couronne avec une petite lueur ambrée derrière.
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  PsBrand.amber.withValues(alpha: .35),
                  PsBrand.amber.withValues(alpha: 0),
                ],
              ),
            ),
            child: const Center(child: PsIcon(PsIconName.crown, size: 52)),
          ),
        ],
      ),
    );
  }
}
