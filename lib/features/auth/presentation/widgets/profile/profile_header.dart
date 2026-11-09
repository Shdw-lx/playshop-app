import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/domain/profile_repository.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile_avatar.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

enum ProfileMenuAction { settings, signOut }

/// Banner, animated wave treatment, avatar, and profile actions.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.wave,
    required this.profile,
    required this.onBack,
    required this.onShare,
    required this.onEditPhoto,
    required this.onEditProfile,
    required this.onMenu,
  });

  final Animation<double> wave;
  final UserProfile? profile;
  final VoidCallback onBack;
  final VoidCallback onShare;
  final VoidCallback onEditPhoto;
  final VoidCallback onEditProfile;
  final ValueChanged<ProfileMenuAction> onMenu;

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
                RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: wave,
                    builder: (_, _) =>
                        CustomPaint(painter: _BannerWavePainter(wave.value)),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: top + 6,
            left: 12,
            child: _GlassIcon(
              icon: Icons.arrow_back_ios_new_rounded,
              label: l10n.actionGoBack,
              onTap: onBack,
            ),
          ),
          Positioned(
            top: top + 6,
            right: 12,
            child: Row(
              children: [
                _GlassIcon(
                  icon: Icons.ios_share_rounded,
                  label: l10n.profileShare,
                  onTap: onShare,
                ),
                const SizedBox(width: 8),
                PopupMenuButton<ProfileMenuAction>(
                  tooltip: l10n.profileMore,
                  color: const Color(0xFF1B1636),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: PsBrand.fieldBorder),
                  ),
                  onSelected: onMenu,
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: ProfileMenuAction.settings,
                      child: Text(
                        l10n.profileSettings,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    PopupMenuItem(
                      value: ProfileMenuAction.signOut,
                      child: Text(
                        l10n.actionSignOut,
                        style: const TextStyle(color: PsBrand.error),
                      ),
                    ),
                  ],
                  child: const _GlassIconBody(icon: Icons.more_vert_rounded),
                ),
              ],
            ),
          ),
          Positioned(
            left: 20,
            top: bannerHeight - 52,
            child: ProfileAvatar(
              name: profile?.displayName ?? '',
              imageUrl: profile?.avatarUrl,
              size: _avatarSize,
              editLabel: l10n.profileChangePhoto,
              onEdit: onEditPhoto,
            ),
          ),
          Positioned(
            right: 20,
            top: bannerHeight + 8,
            child: _SmallGradientButton(
              label: l10n.profileEdit,
              onTap: onEditProfile,
            ),
          ),
        ],
      ),
    );
  }
}

/// Painted wave layers that finish the banner with the page background color.
class _BannerWavePainter extends CustomPainter {
  const _BannerWavePainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final phase = t * 2 * math.pi;

    void layer(
      Color color,
      double alpha,
      double base,
      double amp,
      double shift,
    ) {
      final path = Path()..moveTo(0, h);
      for (var x = 0.0; x <= w; x += 6) {
        final y =
            h - base + math.sin(x / w * 3 * math.pi + phase + shift) * amp;
        path.lineTo(x, y);
      }
      path
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: alpha));
    }

    layer(PsBrand.waveLight, 0.35, 48, 8, 1.2);
    layer(PsBrand.waveDeep, 0.75, 34, 10, 0);
    layer(PsBrand.welcomeBackgroundMid, 1, 18, 7, 2.4);
  }

  @override
  bool shouldRepaint(_BannerWavePainter old) => old.t != t;
}

class _GlassIconBody extends StatelessWidget {
  const _GlassIconBody({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: PsBrand.glassFill,
      border: Border.all(color: PsBrand.glassBorder),
    ),
    child: Icon(icon, size: 20, color: Colors.white),
  );
}

class _GlassIcon extends StatelessWidget {
  const _GlassIcon({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: _GlassIconBody(icon: icon),
    ),
  );
}

class _SmallGradientButton extends StatelessWidget {
  const _SmallGradientButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: Material(
      color: Colors.transparent,
      child: Ink(
        decoration: const ShapeDecoration(
          gradient: PsBrand.vivid,
          shape: StadiumBorder(),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Center(
                widthFactor: 1,
                child: ExcludeSemantics(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
