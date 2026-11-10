import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/features/auth/domain/profile_repository.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_edit_fields.dart';
import 'package:playshop_app/shared/utils/pick_image.dart';
import 'package:playshop_app/shared/utils/validators.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';
import 'package:playshop_app/shared/widgets/ps_text_field.dart';

/// Modifier le profil : champs de la maquette d'origine (nom public,
/// identifiant, biographie, pays, bannière) avec le style des nouveaux écrans.
class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  static final _handleRe = RegExp(r'^[a-z0-9._]{3,30}$');

  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _handle = TextEditingController();
  final _bio = TextEditingController();
  final _country = TextEditingController();

  bool _initialized = false;
  bool _saving = false;
  String? _error;

  // Images choisies, pas encore enregistrées (aperçu immédiat).
  Uint8List? _avatarBytes;
  Uint8List? _bannerBytes;

  @override
  void dispose() {
    _name.dispose();
    _handle.dispose();
    _bio.dispose();
    _country.dispose();
    super.dispose();
  }

  // Préremplit une seule fois, avec les valeurs actuelles.
  void _init(UserProfile profile) {
    if (_initialized) return;
    _initialized = true;
    _name.text = profile.displayName;
    _handle.text = profile.handle ?? '';
    _bio.text = profile.bio ?? '';
    _country.text = profile.country ?? '';
  }

  Future<void> _pick(ProfileImageKind kind) async {
    if (_saving) return;
    try {
      final bytes = await pickProfileImage(kind);
      if (bytes == null || !mounted) return;
      setState(() {
        if (kind == ProfileImageKind.avatar) {
          _avatarBytes = bytes;
        } else {
          _bannerBytes = bytes;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = AppLocalizations.of(context).authErrorGeneric);
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref
          .read(profileRepositoryProvider)
          .updateMe(
            ProfileUpdate(
              displayName: _name.text,
              handle: _handle.text.toLowerCase(),
              bio: _bio.text,
              country: _country.text,
              avatarBytes: _avatarBytes,
              bannerBytes: _bannerBytes,
            ),
          );
      ref.invalidate(myProfileProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.profile);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = l10n.authErrorGeneric);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(myProfileProvider);

    return AuthScaffold(
      wave: false,
      child: profile.when(
        loading: () => const Padding(
          padding: EdgeInsets.only(top: 120),
          child: Center(
            child: CircularProgressIndicator(color: PsBrand.fieldBorderFocus),
          ),
        ),
        error: (_, _) => Padding(
          padding: const EdgeInsets.only(top: 80),
          child: Column(
            children: [
              Text(
                l10n.authErrorGeneric,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: PsBrand.bodyText),
              ),
              const SizedBox(height: 16),
              PsGradientButton(
                label: l10n.actionRetry,
                onPressed: () => ref.invalidate(myProfileProvider),
                expanded: true,
                gradient: PsBrand.vivid,
                pill: true,
              ),
            ],
          ),
        ),
        data: (profile) {
          _init(profile);
          return _formView(l10n, profile);
        },
      ),
    );
  }

  Widget _formView(AppLocalizations l10n, UserProfile profile) {
    return Form(
      key: _form,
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
            displayName: _name.text,
            avatarBytes: _avatarBytes,
            bannerBytes: _bannerBytes,
            onChangeBanner: () => _pick(ProfileImageKind.banner),
            onChangeAvatar: () => _pick(ProfileImageKind.avatar),
          ),
          const SizedBox(height: 18),
          ProfileLabeledField(
            label: l10n.editNameLabel,
            field: PsTextField(
              controller: _name,
              hint: l10n.fieldFullNameHint,
              icon: Icons.person_outline_rounded,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              maxLength: 60,
              enabled: !_saving,
              validator: (value) => Validators.required(value)?.message(l10n),
            ),
          ),
          const SizedBox(height: 10),
          ProfileLabeledField(
            label: l10n.editHandleLabel,
            field: PsTextField(
              controller: _handle,
              hint: 'sofia.martin',
              icon: Icons.alternate_email_rounded,
              textInputAction: TextInputAction.next,
              maxLength: 30,
              enabled: !_saving,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9._]')),
              ],
              validator: (value) {
                final handle = (value ?? '').trim().toLowerCase();
                if (handle.isEmpty) return null;
                return _handleRe.hasMatch(handle)
                    ? null
                    : l10n.fieldHandleInvalid;
              },
            ),
          ),
          const SizedBox(height: 10),
          ProfileLabeledField(
            label: l10n.editBioLabel,
            field: PsTextField(
              controller: _bio,
              hint: l10n.editBioLabel,
              icon: Icons.notes_rounded,
              maxLines: 4,
              minLines: 3,
              maxLength: 160,
              textCapitalization: TextCapitalization.sentences,
              enabled: !_saving,
            ),
          ),
          const SizedBox(height: 10),
          ProfileLabeledField(
            label: l10n.editCountryLabel,
            field: PsTextField(
              controller: _country,
              hint: l10n.editCountryLabel,
              icon: Icons.location_on_outlined,
              textInputAction: TextInputAction.done,
              textCapitalization: TextCapitalization.words,
              maxLength: 60,
              enabled: !_saving,
              onSubmitted: (_) => _save(),
            ),
          ),
          AuthErrorBanner(message: _error),
          const SizedBox(height: 10),
          AuthSubmitButton(
            label: l10n.editSave,
            onPressed: _save,
            loading: _saving,
            showArrow: false,
          ),
        ],
      ),
    );
  }
}
