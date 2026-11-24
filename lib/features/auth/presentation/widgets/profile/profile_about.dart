import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/domain/profile_repository.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_bits.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_country.dart';

class ProfileAbout extends StatelessWidget {
  const ProfileAbout({
    super.key,
    required this.profile,
    required this.locale,
    required this.onEdit,
  });
  final UserProfile? profile;
  final String locale;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = profile;
    if (p == null) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 0),
        child: ProfileSkeletonBar(width: 220),
      );
    }

    Widget row(String label, String value) => Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PsBrand.fieldFill,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: PsBrand.fieldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: PsBrand.fieldHint),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              height: 1.4,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );

    final hasInfo = p.bio != null || p.country != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (p.bio != null) row(l10n.profileAboutBio, p.bio!),
          if (p.country != null)
            row(
              l10n.profileAboutCountry,
              profileCountryLabel(context, p.country)!,
            ),
          if (p.memberSince != null)
            row(
              l10n.profileAboutMember,
              DateFormat.yMMMM(locale).format(p.memberSince!),
            ),
          if (!hasInfo) ...[
            const SizedBox(height: 4),
            Text(
              l10n.profileAboutEmpty,
              style: const TextStyle(fontSize: 14.5, color: PsBrand.bodyText),
            ),
            ProfileAddHint(label: l10n.profileAboutComplete, onTap: onEdit),
          ],
        ],
      ),
    );
  }
}
