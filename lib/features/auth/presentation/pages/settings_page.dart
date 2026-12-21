import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/presentation/widgets/settings/settings_menu.dart';
import 'package:playshop_app/features/auth/presentation/widgets/settings/settings_pane.dart';
import 'package:playshop_app/features/auth/presentation/widgets/settings/settings_sections.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';
import 'package:playshop_app/shared/utils/navigation.dart';

/// Paramètres (maquette 42). Téléphone : la liste, chaque section s'ouvre en
/// page. Grand écran : liste à gauche, section choisie à droite.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  /// Largeur disponible à partir de laquelle on affiche deux panneaux.
  static const twoPaneFrom = 760.0;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  SettingsSection _selected = SettingsSection.account;

  void _open(SettingsSection s, {required bool wide}) {
    final route = s.route;
    if (wide && (s.embeddable || route == null)) {
      setState(() => _selected = s); // s'affiche dans le panneau de droite
    } else if (route != null) {
      context.push(route);
    } else {
      showComingSoon(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= SettingsPage.twoPaneFrom;

          final menu = PsGlowBackground(
            child: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 6, 6, 10),
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: l10n.actionGoBack,
                          onPressed: () =>
                              closeOrGo(context, AppRoutes.profile),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                          ),
                        ),
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              l10n.settingsTitle,
                              textAlign: wide
                                  ? TextAlign.start
                                  : TextAlign.center,
                              style: TextStyle(
                                fontSize: wide ? 24 : 20,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        if (!wide) const SizedBox(width: 48),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SettingsMenu(
                      selected: wide ? _selected : null,
                      onSelect: (s) => _open(s, wide: wide),
                    ),
                  ),
                ],
              ),
            ),
          );

          if (!wide) return menu;
          return Row(
            children: [
              SizedBox(width: box.maxWidth >= 1000 ? 380 : 320, child: menu),
              const VerticalDivider(width: 1, color: PsBrand.fieldBorder),
              Expanded(
                child: KeyedSubtree(
                  key: ValueKey(_selected),
                  child: SettingsPane(section: _selected),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
