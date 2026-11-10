import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/domain/profile_repository.dart';
import 'package:playshop_app/shared/utils/count_format.dart';

/*import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:go_router/go_router.dart';*/

class _ProfileSkeletonBar extends StatelessWidget {
  const _ProfileSkeletonBar({required this.width, this.height = 16});
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .09),
      borderRadius: BorderRadius.circular(8),
    ),
  );
}

class _AddHint extends StatelessWidget {
  const _AddHint({
    required this.label,
    required this.onTap,
    this.fontSize = 15,
  });
  final String label;
  final VoidCallback onTap;
  final double fontSize;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(8),
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        label,
        style: TextStyle(
          fontSize: fontSize,
          fontStyle: FontStyle.italic,
          color: PsBrand.link,
        ),
      ),
    ),
  );
}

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
          _ProfileSkeletonBar(width: 170, height: 24),
          SizedBox(height: 10),
          _ProfileSkeletonBar(width: 120, height: 14),
          SizedBox(height: 10),
          _ProfileSkeletonBar(width: 260, height: 14),
        ],
      );
    }

    final subtitle = [
      if (p.handle != null) '@${p.handle}',
      if (p.country != null) p.country!,
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (p.displayName.isEmpty)
          _AddHint(label: l10n.profileAddName, onTap: onEdit, fontSize: 22)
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
          _AddHint(label: l10n.profileAddBio, onTap: onEdit),
      ],
    );
  }
}

class ProfileStats extends StatelessWidget {
  const ProfileStats({
    super.key,
    required this.profile,
    required this.locale,
    required this.onTap,
  });
  final UserProfile? profile;
  final String locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = profile;

    Widget card(int? value, String label) => Expanded(
      child: Semantics(
        button: true,
        label:
            '${value == null ? '' : formatCount(value, locale: locale)} $label',
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: PsBrand.fieldFill,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: PsBrand.fieldBorder),
            ),
            child: ExcludeSemantics(
              child: Column(
                children: [
                  value == null
                      ? const _ProfileSkeletonBar(width: 40, height: 20)
                      : Text(
                          formatCount(value, locale: locale),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: PsBrand.fieldHint,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return Row(
      children: [
        card(p?.postCount, l10n.profilePosts),
        const SizedBox(width: 10),
        card(p?.followerCount, l10n.profileFollowers),
        const SizedBox(width: 10),
        card(p?.followingCount, l10n.profileFollowing),
      ],
    );
  }
}

class ProfileRoleChips extends StatelessWidget {
  const ProfileRoleChips({
    super.key,
    required this.profile,
    required this.onTap,
  });
  final UserProfile? profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final roles = profile?.roles ?? const <ProfileRole>{};

    Widget chip(String label, {bool active = false}) => Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active
                  ? PsBrand.violet.withValues(alpha: .18)
                  : PsBrand.fieldFill,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: active ? PsBrand.fieldBorderFocus : PsBrand.fieldBorder,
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
        chip(l10n.profileMyShops),
      ],
    );
  }
}

class ProfileTabs extends StatelessWidget {
  const ProfileTabs({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.labels,
  });
  final int selected;
  final ValueChanged<int> onChanged;
  final List<String> labels;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < labels.length; i++)
        Padding(
          padding: const EdgeInsets.only(right: 24),
          child: Semantics(
            button: true,
            selected: selected == i,
            label: labels[i],
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => onChanged(i),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: ExcludeSemantics(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: PsDurations.panel,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: selected == i
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: selected == i
                              ? Colors.white
                              : PsBrand.fieldHint,
                        ),
                        child: Text(labels[i]),
                      ),
                      const SizedBox(height: 2),
                      AnimatedOpacity(
                        opacity: selected == i ? 1 : 0,
                        duration: PsDurations.panel,
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          size: 16,
                          color: PsBrand.amber,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}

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
        child: _ProfileSkeletonBar(width: 220),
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
          if (p.country != null) row(l10n.profileAboutCountry, p.country!),
          row(
            l10n.profileAboutMember,
            DateFormat.yMMMM(locale).format(p.memberSince),
          ),
          if (!hasInfo) ...[
            const SizedBox(height: 4),
            Text(
              l10n.profileAboutEmpty,
              style: const TextStyle(fontSize: 14.5, color: PsBrand.bodyText),
            ),
            _AddHint(label: l10n.profileAboutComplete, onTap: onEdit),
          ],
        ],
      ),
    );
  }
}
