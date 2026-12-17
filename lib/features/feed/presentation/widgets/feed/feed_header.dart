import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';
import 'package:playshop_app/shared/widgets/ps_round_button.dart';

/// En-tête du fil : recherche, logo, notifications (maquettes F1/F2).
class FeedHeader extends StatelessWidget {
  const FeedHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        PsRoundButton(
          icon: Icons.search_rounded,
          label: l10n.feedSearch,
          onPressed: () => context.go(AppRoutes.shops),
        ),
        Expanded(
          child: Center(
            child: Semantics(
              header: true,
              label: l10n.appName,
              excludeSemantics: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  const PsIcon(PsIconName.playshopMark, size: 30),
                  Text(
                    l10n.appName,
                    style: PsText.title.copyWith(
                      fontSize: 22,
                      color: context.ps.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        PsRoundButton(
          icon: Icons.notifications_none_rounded,
          label: l10n.feedNotifications,
          onPressed: () => showComingSoon(context),
        ),
      ],
    );
  }
}
