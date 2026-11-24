import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/auth/data/handle_checker.dart';
import 'package:playshop_app/features/auth/domain/profile_repository.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_edit_fields.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_handle_status.dart';
import 'package:playshop_app/shared/utils/validators.dart';
import 'package:playshop_app/shared/widgets/ps_country_field.dart';
import 'package:playshop_app/shared/widgets/ps_text_field.dart';

/// Formulaire « Modifier le profil » : champs de la maquette d'origine.
class ProfileEditForm extends StatelessWidget {
  const ProfileEditForm({
    super.key,
    required this.formKey,
    required this.profile,
    required this.name,
    required this.handle,
    required this.bio,
    required this.country,
    required this.saving,
    required this.error,
    required this.avatarBytes,
    required this.bannerBytes,
    required this.onPickAvatar,
    required this.onPickBanner,
    required this.onSave,
    required this.countryCode,
    required this.onCountry,
    required this.handleChecker,
  });

  final GlobalKey<FormState> formKey;
  final UserProfile profile;
  final TextEditingController name;
  final TextEditingController handle;
  final TextEditingController bio;
  final TextEditingController country;
  final bool saving;
  final String? error;
  final Uint8List? avatarBytes;
  final Uint8List? bannerBytes;
  final VoidCallback onPickAvatar;
  final VoidCallback onPickBanner;
  final VoidCallback onSave;
  final String? countryCode;
  final ValueChanged<String> onCountry;
  final HandleChecker handleChecker;

  // Mêmes règles que le serveur : 3 à 30 caractères, sans « . » ni « _ »
  // au début ou à la fin.
  static final _handleRe = RegExp(r'^[a-z0-9][a-z0-9._]{1,28}[a-z0-9]$');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Form(
      key: formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.editProfileTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 20),
          ProfileEditBanner(
            profile: profile,
            displayName: name.text,
            avatarBytes: avatarBytes,
            bannerBytes: bannerBytes,
            onChangeBanner: onPickBanner,
            onChangeAvatar: onPickAvatar,
          ),
          const SizedBox(height: 18),
          ProfileLabeledField(
            label: l10n.editNameLabel,
            field: PsTextField(
              controller: name,
              hint: l10n.fieldFullNameHint,
              icon: Icons.person_outline_rounded,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              maxLength: 60,
              enabled: !saving,
              validator: (value) => Validators.required(value)?.message(l10n),
            ),
          ),
          HandleStatusLine(checker: handleChecker),
          const SizedBox(height: 10),
          ProfileLabeledField(
            label: l10n.editHandleLabel,
            field: PsTextField(
              controller: handle,
              hint: 'sofia.martin',
              icon: Icons.alternate_email_rounded,
              textInputAction: TextInputAction.next,
              maxLength: 30,
              enabled: !saving,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9._]')),
              ],
              validator: (value) {
                final text = (value ?? '').trim().toLowerCase();
                if (text.isEmpty) {
                  return Validators.required(value)?.message(l10n);
                }
                return _handleRe.hasMatch(text)
                    ? null
                    : l10n.fieldHandleInvalid;
              },
            ),
          ),
          const SizedBox(height: 10),
          ProfileLabeledField(
            label: l10n.editBioLabel,
            field: PsTextField(
              controller: bio,
              hint: l10n.editBioLabel,
              icon: Icons.notes_rounded,
              maxLines: 4,
              minLines: 3,
              maxLength: 160,
              textCapitalization: TextCapitalization.sentences,
              enabled: !saving,
            ),
          ),
          const SizedBox(height: 10),
          ProfileLabeledField(
            label: l10n.editCountryLabel,
            field: PsCountryField(
              controller: country,
              hint: l10n.editCountryLabel,
              enabled: !saving,
              onPicked: onCountry,
              // Un ancien texte libre n'est pas un pays : à re-choisir.
              validator: (v) => (v ?? '').isEmpty || countryCode != null
                  ? null
                  : l10n.editCountryPick,
            ),
          ),
          AuthErrorBanner(message: error),
          const SizedBox(height: 10),
          AuthSubmitButton(
            label: l10n.editSave,
            onPressed: onSave,
            loading: saving,
            showArrow: false,
          ),
        ],
      ),
    );
  }
}
