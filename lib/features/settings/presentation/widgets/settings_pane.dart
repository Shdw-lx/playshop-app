import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/favorites/presentation/pages/favorites_page.dart';
import 'package:playshop_app/features/interests/presentation/pages/interests_page.dart';
import 'package:playshop_app/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:playshop_app/features/profile/presentation/pages/statuses_page.dart';
import 'package:playshop_app/features/settings/presentation/pages/security_page.dart';
import 'package:playshop_app/features/settings/presentation/widgets/settings_sections.dart';
import 'package:playshop_app/shared/widgets/pane_scope.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';

/// Contenu d'une section dans le panneau de droite des Paramètres.
class SettingsPane extends StatelessWidget {
  const SettingsPane({super.key, required this.section});

  final SettingsSection section;

  @override
  Widget build(BuildContext context) {
    return PaneScope(
      child: switch (section) {
        SettingsSection.account => const EditProfilePage(),
        SettingsSection.statuses => const StatusesPage(),
        SettingsSection.favorites => const FavoritesPage(),
        SettingsSection.interests => const InterestsPage(),
        SettingsSection.security => const SecurityPage(),
        _ => _Soon(section: section),
      },
    );
  }
}

class _Soon extends StatelessWidget {
  const _Soon({required this.section});

  final SettingsSection section;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: PsGlowBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              Icon(section.icon, size: 40, color: PsBrand.bodyText),
              Text(
                section.title(l10n),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              Text(
                l10n.commonComingSoon,
                style: const TextStyle(fontSize: 14.5, color: PsBrand.bodyText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
