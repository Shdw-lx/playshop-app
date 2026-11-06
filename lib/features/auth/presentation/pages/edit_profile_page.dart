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
import 'package:playshop_app/features/auth/presentation/widgets/profile_avatar.dart';
import 'package:playshop_app/shared/utils/validators.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';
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

  @override
  void dispose() {
    _name.dispose();
    _handle.dispose();
    _bio.dispose();
    _country.dispose();
    super.dispose();
  }

  // Préremplit une seule fois, avec les valeurs actuelles.
  void _init(UserProfile p) {
    if (_initialized) return;
    _initialized = true;
    _name.text = p.displayName;
    _handle.text = p.handle ?? '';
    _bio.text = p.bio ?? '';
    _country.text = p.country ?? '';
  }

  void _soon() {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).commonComingSoon)),
      );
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
    final async = ref.watch(myProfileProvider);

    return AuthScaffold(
      child: async.when(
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
        data: (p) {
          _init(p);
          return _formView(context, l10n, p);
        },
      ),
    );
  }

  Widget _formView(BuildContext context, AppLocalizations l10n, UserProfile p) {
    Widget labeled(String label, Widget field) => Column(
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
          // Bannière (grillage animé si pas d'image) + avatar qui la chevauche.
          SizedBox(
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
                          imageUrl: p.bannerUrl,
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
                                onTap: _soon,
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
                    name: _name.text,
                    imageUrl: p.avatarUrl,
                    size: 90,
                    editLabel: l10n.profileChangePhoto,
                    onEdit: _soon,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          labeled(
            l10n.editNameLabel,
            PsTextField(
              controller: _name,
              hint: l10n.fieldFullNameHint,
              icon: Icons.person_outline_rounded,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              maxLength: 60,
              enabled: !_saving,
              validator: (v) => Validators.required(v)?.message(l10n),
            ),
          ),
          const SizedBox(height: 10),
          labeled(
            l10n.editHandleLabel,
            PsTextField(
              controller: _handle,
              hint: 'sofia.martin',
              icon: Icons.alternate_email_rounded,
              textInputAction: TextInputAction.next,
              maxLength: 30,
              enabled: !_saving,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9._]')),
              ],
              // Facultatif ; s'il est rempli, il doit respecter le format.
              // L'unicité sera vérifiée par le serveur.
              validator: (v) {
                final t = (v ?? '').trim().toLowerCase();
                if (t.isEmpty) return null;
                return _handleRe.hasMatch(t) ? null : l10n.fieldHandleInvalid;
              },
            ),
          ),
          const SizedBox(height: 10),
          labeled(
            l10n.editBioLabel,
            PsTextField(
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
          labeled(
            l10n.editCountryLabel,
            PsTextField(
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