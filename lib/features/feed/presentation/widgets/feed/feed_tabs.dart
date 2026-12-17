import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';
import 'package:playshop_app/shared/widgets/ps_sliding_tabs.dart';

/// Onglets du fil : Boutiques · Pour toi · Près de moi (maquettes F1/F2).
/// « Pour toi » est le fil actuel ; « Boutiques » ouvre la liste des
/// boutiques ; « Près de moi » attend le backend.
class FeedTabs extends StatelessWidget {
  const FeedTabs({super.key, this.maxWidth = 300});

  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: PsSlidingTabs(
        labels: [l10n.feedTabShops, l10n.feedTabForYou, l10n.feedTabNearby],
        selected: 1,
        minItemWidth: 90,
        onChanged: (i) {
          if (i == 0) context.go(AppRoutes.shops);
          if (i == 2) showComingSoon(context);
        },
      ),
    );
  }
}
