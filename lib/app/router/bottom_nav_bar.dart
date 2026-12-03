import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/nav_badge.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Barre du bas (téléphone) : Accueil, Découvrir, [+], Messages, Profil.
class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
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
    final p = context.ps;

    return DecoratedBox(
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
                () => onSelect(0),
              ),
              _NavItem(
                PsIconName.discover,
                l10n.navDiscover,
                current == 1,
                () => onSelect(1),
              ),
              _CreateButton(label: l10n.navCreate, onTap: onCreate),
              _NavItem(
                PsIconName.chat,
                l10n.navMessages,
                current == 2,
                () => onSelect(2),
                badge: unread,
              ),
              _NavItem(
                PsIconName.profile,
                l10n.navProfile,
                current == 3,
                () => onSelect(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem(
    this.icon,
    this.label,
    this.selected,
    this.onTap, {
    this.badge = 0,
  });

  final PsIconName icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    final color = selected ? p.accent : p.textSecondary;

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: badge > 0
            ? '$label, ${AppLocalizations.of(context).messagesUnreadCount(badge)}'
            : label,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          // Rétrécit au lieu de déborder si la place manque (fenêtre minuscule).
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  clipBehavior: Clip.none,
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
                            ? PsIcon(icon, key: const ValueKey('on'))
                            : PsIcon(
                                icon,
                                key: const ValueKey('off'),
                                outlined: true,
                                color: color,
                              ),
                      ),
                    ),
                    if (badge > 0)
                      Positioned(top: -4, right: -8, child: NavBadge(badge)),
                  ],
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
