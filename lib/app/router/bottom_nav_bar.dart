import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/nav_badge.dart';
import 'package:playshop_app/app/router/nav_create_button.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_glass_card.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Barre du bas (téléphone) : pilule de verre flottante.
/// Accueil, Découvrir, [+], Messages, Profil.
class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.current,
    required this.unread,
    required this.onSelect,
    required this.onCreate,
  });

  static const double _height = 64;

  final int current;
  final int unread;
  final ValueChanged<int> onSelect;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: PsGlassCard(
          blur: true,
          radius: _height / 2,
          padding: EdgeInsets.zero,
          child: SizedBox(
            height: _height,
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
                Expanded(
                  child: Center(
                    child: NavCreateButton(
                      label: l10n.navCreate,
                      onTap: onCreate,
                    ),
                  ),
                ),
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
    final color = selected ? p.accentViolet : p.textSecondary;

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
                  style: PsText.caption.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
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
