import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/domain/profile_repository.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile_avatar.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

/// Reusable labeled field layout for profile forms.
class ProfileLabeledField extends StatelessWidget {
  const ProfileLabeledField({
    super.key,
    required this.label,
    required this.field,
  });

  final String label;
  final Widget field;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 6, bottom: 6),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: PsBrand.fieldHint,
          ),
        ),
      ),
      field,
    ],
  );
}

/// Editable banner and avatar preview shared by profile editing screens.
/// Bannière et avatar modifiables du formulaire de profil.
class ProfileEditBanner extends StatelessWidget {
  const ProfileEditBanner({
    super.key,
    required this.profile,
    required this.displayName,
    required this.onChangeBanner,
    required this.onChangeAvatar,
    this.avatarBytes,
    this.bannerBytes,
  });

  final UserProfile profile;
  final String displayName;
  final VoidCallback onChangeBanner;
  final VoidCallback onChangeAvatar;

  /// Aperçu des images choisies (pas encore enregistrées).
  final Uint8List? avatarBytes;
  final Uint8List? bannerBytes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return SizedBox(
      height: 160,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 120,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PsMediaFrame(
                    gradient: PsBrand.fallbackMedia,
                    imageUrl: profile.bannerUrl,
                    imageBytes: bannerBytes ?? profile.bannerBytes,
                    radius: 20,
                  ),
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: Semantics(
                      button: true,
                      label: l10n.editChangeBanner,
                      child: Material(
                        color: PsBrand.glassFill,
                        shape: const StadiumBorder(
                          side: BorderSide(color: PsBrand.glassBorder),
                        ),
                        child: InkWell(
                          customBorder: const StadiumBorder(),
                          onTap: onChangeBanner,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            child: ExcludeSemantics(
                              child: Text(
                                l10n.editChangeBanner,
                                style: const TextStyle(
                                  fontSize: 13,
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
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            top: 70,
            child: ProfileAvatar(
              name: displayName,
              imageUrl: profile.avatarUrl,
              imageBytes: avatarBytes ?? profile.avatarBytes,
              size: 90,
              editLabel: l10n.profileChangePhoto,
              onEdit: onChangeAvatar,
            ),
          ),
        ],
      ),
    );
  }
}
