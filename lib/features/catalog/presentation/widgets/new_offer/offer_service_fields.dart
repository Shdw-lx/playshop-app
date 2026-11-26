import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';
import 'package:playshop_app/shared/widgets/ps_filter_chip.dart';
import 'package:playshop_app/shared/widgets/ps_shortcut_row.dart';

/// Lignes propres à une prestation (maquette 60). Le serveur ne les
/// enregistre pas encore : elles ouvrent « Bientôt disponible ».
class OfferServiceFields extends StatelessWidget {
  const OfferServiceFields({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final soon = l10n.commonComingSoon;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 8),
          child: Text(
            l10n.offerServicePricing,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: PsBrand.fieldHint,
            ),
          ),
        ),
        Row(
          children: [
            PsFilterChip(
              label: l10n.offerServiceFixed,
              selected: true,
              onTap: () {},
            ),
            const SizedBox(width: 8),
            PsFilterChip(
              label: l10n.offerServiceQuote,
              selected: false,
              onTap: () => showComingSoon(context),
            ),
          ],
        ),
        const SizedBox(height: 16),
        PsShortcutRow(
          icon: Icons.timer_outlined,
          title: l10n.offerServiceDuration,
          subtitle: soon,
          onTap: () => showComingSoon(context),
        ),
        const SizedBox(height: 12),
        PsShortcutRow(
          icon: Icons.place_outlined,
          title: l10n.offerServicePlace,
          subtitle: soon,
          onTap: () => showComingSoon(context),
        ),
        const SizedBox(height: 12),
        PsShortcutRow(
          icon: Icons.calendar_month_outlined,
          title: l10n.offerServiceCalendar,
          subtitle: soon,
          onTap: () => showComingSoon(context),
        ),
      ],
    );
  }
}
