import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/domain/profile_repository.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_bits.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/shared/utils/count_format.dart';

class ProfileStats extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = profile;
    // Les publications viennent du fil de l'utilisateur.
    final postCount = p == null
        ? null
        : (ref.watch(feedControllerProvider).value?.length ?? p.postCount);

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
                      ? const ProfileSkeletonBar(width: 40, height: 20)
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
        card(postCount, l10n.profilePosts),
        const SizedBox(width: 10),
        card(p?.followerCount, l10n.profileFollowers),
        const SizedBox(width: 10),
        card(p?.followingCount, l10n.profileFollowing),
      ],
    );
  }
}
