import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/auth/data/handle_checker.dart';
import 'package:playshop_app/features/auth/domain/profile_repository.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_edit_fields.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_edit_hero.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_edit_wide.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_handle_status.dart';
import 'package:playshop_app/shared/utils/validators.dart';
import 'package:playshop_app/shared/widgets/ps_country_field.dart';
import 'package:playshop_app/shared/widgets/ps_text_field.dart';

/// Formulaire « Modifier le profil » : une colonne sur téléphone, grille avec
/// en-tête lumineux sur grand écran (≥ 640 px de large).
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
    required this.onReset,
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
  final VoidCallback onReset;
  final String? countryCode;
  final ValueChanged<String> onCountry;
  final HandleChecker handleChecker;

  static const _wideFrom = 640.0;

  // Mêmes règles que le serveur : 3 à 30 caractères, sans « . » ni « _ »
  // au début ou à la fin.
  static final _handleRe = RegExp(r'^[a-z0-9][a-z0-9._]{1,28}[a-z0-9]$');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final nameField = ProfileLabeledField(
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
    );

    final handleField = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
              return _handleRe.hasMatch(text) ? null : l10n.fieldHandleInvalid;
            },
          ),
        ),
        HandleStatusLine(checker: handleChecker),
      ],
    );

    final bioField = ProfileLabeledField(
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
    );

    final countryField = ProfileLabeledField(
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
    );

    final save = AuthSubmitButton(
      label: l10n.editSave,
      onPressed: onSave,
      loading: saving,
      showArrow: false,
    );

    return Form(
      key: formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: LayoutBuilder(
        builder: (context, box) {
          if (box.maxWidth >= _wideFrom) {
            return ProfileEditWide(
              hero: ProfileEditHero(
                profile: profile,
                name: name,
                handle: handle,
                avatarBytes: avatarBytes,
                bannerBytes: bannerBytes,
                onChangeAvatar: onPickAvatar,
                onChangeBanner: onPickBanner,
              ),
              nameField: nameField,
              handleField: handleField,
              bioField: bioField,
              countryField: countryField,
              errorBanner: AuthErrorBanner(message: error),
              save: save,
              resetLabel: l10n.editReset,
              onReset: saving ? () {} : onReset,
            );
          }
          return Column(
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
              nameField,
              const SizedBox(height: 10),
              handleField,
              const SizedBox(height: 10),
              bioField,
              const SizedBox(height: 10),
              countryField,
              AuthErrorBanner(message: error),
              const SizedBox(height: 28),
              save,
            ],
          );
        },
      ),
    );
  }
}
