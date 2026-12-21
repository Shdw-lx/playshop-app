import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

enum _Entry { settings, signOut }

/// Menu « ⋮ » du profil : Paramètres et Se déconnecter.
class ProfileMenuButton extends StatelessWidget {
  const ProfileMenuButton({
    super.key,
    required this.onSettings,
    required this.onSignOut,
    this.child,
  });

  /// Le bouton affiché (le « ⋮ » en verre).
  final Widget? child;
  final VoidCallback onSettings;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PopupMenuButton<_Entry>(
      tooltip: l10n.profileMore,
      position: PopupMenuPosition.under,
      offset: const Offset(0, 8),
      elevation: 12,
      color: const Color(0xF2171233),
      shadowColor: Colors.black,
      surfaceTintColor: Colors.transparent,
      constraints: const BoxConstraints(minWidth: 230),
      padding: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: Colors.white.withValues(alpha: .14)),
      ),
      onSelected: (e) => switch (e) {
        _Entry.settings => onSettings(),
        _Entry.signOut => onSignOut(),
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: _Entry.settings,
          height: 52,
          child: _Row(
            label: l10n.profileSettings,
            icon: const PsIcon(
              PsIconName.settings,
              size: 20,
              outlined: true,
              color: Colors.white,
            ),
            color: Colors.white,
            chip: PsBrand.fieldFill,
          ),
        ),
        const PopupMenuDivider(height: 1),
        PopupMenuItem(
          value: _Entry.signOut,
          height: 52,
          child: _Row(
            label: l10n.actionSignOut,
            icon: const Icon(
              Icons.logout_rounded,
              size: 20,
              color: PsBrand.error,
            ),
            color: PsBrand.error,
            chip: const Color(0x33FF5A5F),
          ),
        ),
      ],
      child:
          child ??
          Container(
            width: 40,
            height: 40,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withValues(alpha: .35),
              border: Border.all(color: Colors.white.withValues(alpha: .18)),
            ),
            child: const Icon(
              Icons.more_vert_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.icon,
    required this.color,
    required this.chip,
  });

  final String label;
  final Widget icon;
  final Color color;
  final Color chip;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: chip,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Center(child: icon),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }
}
