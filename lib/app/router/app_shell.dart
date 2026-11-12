import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Coque de navigation : Accueil, Découvrir, [+], Messages, Profil.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;
    final current = navigationShell.currentIndex;

    void go(int i) =>
        navigationShell.goBranch(i, initialLocation: i == current);

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: p.background,
          border: Border(top: BorderSide(color: p.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                _NavItem(
                  PsIconName.home,
                  l10n.navHome,
                  current == 0,
                  () => go(0),
                ),
                _NavItem(
                  PsIconName.discover,
                  l10n.navDiscover,
                  current == 1,
                  () => go(1),
                ),
                _CreateButton(
                  label: l10n.navCreate,
                  onTap: () => context.push(AppRoutes.create),
                ),
                _NavItem(
                  PsIconName.chat,
                  l10n.navMessages,
                  current == 2,
                  () => go(2),
                ),
                _NavItem(
                  PsIconName.profile,
                  l10n.navProfile,
                  current == 3,
                  () => go(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem(this.icon, this.label, this.selected, this.onTap);

  final PsIconName icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    final color = selected ? p.accent : p.textSecondary;

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          // Rétrécit au lieu de déborder si la place manque (fenêtre minuscule).
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: PsDurations.icon,
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: selected
                        ? [
                            BoxShadow(
                              color: p.accent.withValues(alpha: 0.45),
                              blurRadius: 14,
                            ),
                          ]
                        : const [],
                  ),
                  child: AnimatedSwitcher(
                    duration: PsDurations.icon,
                    child: selected
                        // Actif : icône pleine, dégradés d'origine.
                        ? PsIcon(icon, key: const ValueKey('on'))
                        // Inactif : contour grisé.
                        : PsIcon(
                            icon,
                            key: const ValueKey('off'),
                            outlined: true,
                            color: color,
                          ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CreateButton extends StatelessWidget {
  const _CreateButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          child: Center(
            child: Container(
              width: 48,
              height: 36,
              decoration: BoxDecoration(
                gradient: PsGradients.primaryDeep,
                borderRadius: BorderRadius.circular(PsRadius.md),
                boxShadow: [
                  BoxShadow(
                    color: context.ps.accent.withValues(alpha: 0.4),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: const Icon(Icons.add, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
