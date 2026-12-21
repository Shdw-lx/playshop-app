import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/profile/domain/profile_repository.dart';

class ProfileRoleChips extends StatelessWidget {
  const ProfileRoleChips({
    super.key,
    required this.profile,
    required this.onTap,
    required this.onMyShops,
  });
  final UserProfile? profile;
  final VoidCallback onTap;

  /// Action du bouton « Mes boutiques ».
  final VoidCallback onMyShops;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final roles = profile?.roles ?? const <ProfileRole>{};

    Widget chip(String label, {bool active = false, VoidCallback? action}) =>
        Expanded(
          child: Semantics(
            button: true,
            selected: active,
            label: label,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: action ?? onTap,
              child: Container(
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active
                      ? PsBrand.violet.withValues(alpha: .18)
                      : PsBrand.fieldFill,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: active
                        ? PsBrand.fieldBorderFocus
                        : PsBrand.fieldBorder,
                  ),
                ),
                child: ExcludeSemantics(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (active) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.check_rounded,
                          size: 15,
                          color: Colors.white,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

    return Row(
      children: [
        chip(
          l10n.profileRoleClient,
          active: roles.contains(ProfileRole.client),
        ),
        const SizedBox(width: 10),
        chip(
          l10n.profileRoleCreator,
          active: roles.contains(ProfileRole.creator),
        ),
        const SizedBox(width: 10),
        chip(l10n.profileMyShops, action: onMyShops),
      ],
    );
  }
}
