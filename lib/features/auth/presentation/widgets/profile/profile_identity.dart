import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/domain/profile_repository.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_bits.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_country.dart';

class ProfileIdentity extends StatelessWidget {
  const ProfileIdentity({
    super.key,
    required this.profile,
    required this.onEdit,
  });
  final UserProfile? profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = profile;
    if (p == null) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileSkeletonBar(width: 170, height: 24),
          SizedBox(height: 10),
          ProfileSkeletonBar(width: 120, height: 14),
          SizedBox(height: 10),
          ProfileSkeletonBar(width: 260, height: 14),
        ],
      );
    }

    final subtitle = [
      if (p.handle != null) '@${p.handle}',
      if (p.country != null) profileCountryLabel(context, p.country)!,
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (p.displayName.isEmpty)
          ProfileAddHint(
            label: l10n.profileAddName,
            onTap: onEdit,
            fontSize: 22,
          )
        else
          Row(
            children: [
              Flexible(
                child: Semantics(
                  header: true,
                  child: Text(
                    p.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: PsBrand.fieldFill,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: PsBrand.fieldBorder),
                ),
                child: Text(
                  l10n.profileRoleClient,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 13.5, color: PsBrand.fieldHint),
          ),
        ],
        const SizedBox(height: 8),
        if (p.bio != null)
          Text(
            p.bio!,
            style: const TextStyle(
              fontSize: 15,
              height: 1.4,
              color: PsBrand.bodyText,
            ),
          )
        else
          ProfileAddHint(label: l10n.profileAddBio, onTap: onEdit),
      ],
    );
  }
}
