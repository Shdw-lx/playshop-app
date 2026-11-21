import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/domain/profile_repository.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_banner_wave.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_header_buttons.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile_avatar.dart';
import 'package:playshop_app/shared/widgets/ps_back_button.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Bannière, avatar et actions du profil d'un autre utilisateur.
class PublicProfileHeader extends StatelessWidget {
  const PublicProfileHeader({
    super.key,
    required this.wave,
    required this.profile,
    required this.onBack,
    required this.onShare,
    required this.onFollow,
  });

  final Animation<double> wave;
  final UserProfile? profile;
  final VoidCallback onBack;
  final VoidCallback onShare;
  final VoidCallback onFollow;

  static const _bannerHeight = 168.0;
  static const _avatarSize = 100.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final bannerHeight = _bannerHeight + top;

    return SizedBox(
      height: bannerHeight + 52,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: bannerHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                PsMediaFrame(
                  gradient: PsBrand.fallbackMedia,
                  imageUrl: profile?.bannerUrl,
                  radius: 0,
                ),
                ProfileBannerWave(wave: wave),
              ],
            ),
          ),
          Positioned(
            top: top + 6,
            left: 8,
            child: PsBackButton(
              label: l10n.actionGoBack,
              onPressed: onBack,
              circled: true,
            ),
          ),
          Positioned(
            top: top + 6,
            right: 8,
            child: ProfileGlassIcon(
              icon: Icons.ios_share_rounded,
              label: l10n.profileShare,
              onTap: onShare,
            ),
          ),
          Positioned(
            left: 20,
            top: bannerHeight - 52,
            child: ProfileAvatar(
              name: profile?.displayName ?? '',
              imageUrl: profile?.avatarUrl,
              size: _avatarSize,
            ),
          ),
          Positioned(
            right: 20,
            top: bannerHeight + 8,
            child: ProfileSmallGradientButton(
              label: l10n.profileFollow,
              onTap: onFollow,
            ),
          ),
        ],
      ),
    );
  }
}
