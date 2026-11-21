import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/domain/profile_repository.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_bits.dart';

/// Nom, @pseudo et bio d'un autre utilisateur (sans invitations à compléter).
class PublicProfileIdentity extends StatelessWidget {
  const PublicProfileIdentity({super.key, required this.profile});

  final UserProfile? profile;

  @override
  Widget build(BuildContext context) {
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
    final name = p.displayName.isNotEmpty ? p.displayName : '@${p.handle}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        if (p.handle != null && p.displayName.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            '@${p.handle}',
            style: const TextStyle(fontSize: 13.5, color: PsBrand.fieldHint),
          ),
        ],
        if (p.bio != null) ...[
          const SizedBox(height: 8),
          Text(
            p.bio!,
            style: const TextStyle(
              fontSize: 15,
              height: 1.4,
              color: PsBrand.bodyText,
            ),
          ),
        ],
      ],
    );
  }
}
