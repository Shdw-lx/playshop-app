import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Pastille de verre verticale, posée au-dessus de la page (aucun fond).
/// Ordre : Accueil, Découvrir, [+], Messages, Profil.
class SideNavPill extends StatelessWidget {
  const SideNavPill({
    super.key,
    required this.current,
    required this.unread,
    required this.onSelect,
    required this.onCreate,
  });

  final int current;
  final int unread;
  final ValueChanged<int> onSelect;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    Widget item(int i, PsIconName icon, String label, {int badge = 0}) =>
        _PillItem(
          icon: icon,
          label: label,
          selected: current == i,
          badge: badge,
          onTap: () => onSelect(i),
        );

    return Positioned(
      left: 12,
      top: 0,
      bottom: 0,
      child: Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(40),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              width: 68,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .06),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: Colors.white.withValues(alpha: .14)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  item(0, PsIconName.home, l10n.navHome),
                  item(1, PsIconName.discover, l10n.navDiscover),
                  _CreateItem(label: l10n.navCreate, onTap: onCreate),
                  item(2, PsIconName.chat, l10n.navMessages, badge: unread),
                  item(3, PsIconName.profile, l10n.navProfile),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PillItem extends StatelessWidget {
  const _PillItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.badge,
    required this.onTap,
  });

  final PsIconName icon;
  final String label;
  final bool selected;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    final color = selected ? p.accent : p.textSecondary;

    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          radius: 28,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? p.accent.withValues(alpha: .16) : null,
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: p.accent.withValues(alpha: .45),
                        blurRadius: 16,
                      ),
                    ]
                  : const [],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                PsIcon(icon, size: 26, outlined: true, color: color),
                if (badge > 0)
                  Positioned(
                    top: 2,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        color: PsBrand.error,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        badge > 99 ? '99+' : '$badge',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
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

class _CreateItem extends StatelessWidget {
  const _CreateItem({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          child: Container(
            width: 48,
            height: 40,
            decoration: BoxDecoration(
              gradient: PsGradients.primaryDeep,
              borderRadius: BorderRadius.circular(PsRadius.md),
              boxShadow: [
                BoxShadow(
                  color: context.ps.accent.withValues(alpha: .4),
                  blurRadius: 12,
                ),
              ],
            ),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
