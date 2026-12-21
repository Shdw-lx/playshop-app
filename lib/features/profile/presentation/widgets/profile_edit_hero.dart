import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/profile/domain/profile_repository.dart';
import 'package:playshop_app/features/profile/presentation/widgets/profile_avatar.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// En-tête du formulaire sur grand écran : bannière, photo, nom, @identifiant
/// et boutons « Changer la photo / la bannière ».
class ProfileEditHero extends StatelessWidget {
  const ProfileEditHero({
    super.key,
    required this.profile,
    required this.name,
    required this.handle,
    required this.avatarBytes,
    required this.bannerBytes,
    required this.onChangeAvatar,
    required this.onChangeBanner,
  });

  final UserProfile profile;
  final TextEditingController name;
  final TextEditingController handle;
  final Uint8List? avatarBytes;
  final Uint8List? bannerBytes;
  final VoidCallback onChangeAvatar;
  final VoidCallback onChangeBanner;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SizedBox(
      height: 290,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 270,
            child: Stack(
              fit: StackFit.expand,
              children: [
                PsMediaFrame(
                  gradient: PsBrand.fallbackMedia,
                  imageUrl: profile.bannerUrl,
                  imageBytes: bannerBytes ?? profile.bannerBytes,
                  radius: 0,
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [PsColors.clear, Color(0xCC0B0826)],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 28,
            top: 36,
            child: ProfileAvatar(
              name: name.text,
              imageUrl: profile.avatarUrl,
              imageBytes: avatarBytes ?? profile.avatarBytes,
              size: 120,
              editLabel: l10n.profileChangePhoto,
              onEdit: onChangeAvatar,
            ),
          ),
          Positioned(
            left: 196,
            right: 24,
            top: 116,
            child: ListenableBuilder(
              listenable: Listenable.merge([name, handle]),
              builder: (_, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Text(
                    name.text.isEmpty ? profile.displayName : name.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    handle.text.isEmpty ? '' : '@${handle.text}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      color: PsBrand.bodyText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _PillButton(
                    label: l10n.profileChangePhoto,
                    onTap: onChangeAvatar,
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 24,
            right: 24,
            child: _PillButton(
              label: l10n.editChangeBanner,
              onTap: onChangeBanner,
            ),
          ),
        ],
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  const _PillButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: PsBrand.glassFill,
        shape: const StadiumBorder(
          side: BorderSide(color: PsBrand.glassBorder),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                const Icon(
                  Icons.photo_camera_outlined,
                  size: 18,
                  color: Colors.white,
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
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
