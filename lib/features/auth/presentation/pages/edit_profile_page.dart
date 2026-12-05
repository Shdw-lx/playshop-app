import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/data/handle_checker.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/features/auth/domain/profile_repository.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_edit_form.dart';
import 'package:playshop_app/features/auth/presentation/widgets/profile/profile_country.dart';
import 'package:playshop_app/shared/utils/pick_image.dart';
import 'package:playshop_app/shared/widgets/pane_scope.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Modifier le profil : état et actions ; le formulaire est [ProfileEditForm].
class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _handle = TextEditingController();
  final _bio = TextEditingController();
  final _country = TextEditingController();

  late final _checker = HandleChecker(
    (h) => ref.read(profileRepositoryProvider).checkUsername(h),
  );
  String? _currentHandle;
  String? _countryCode;
  bool _initialized = false;
  bool _saving = false;
  String? _error;

  Uint8List? _avatarBytes;
  Uint8List? _bannerBytes;

  @override
  void initState() {
    super.initState();
    _handle.addListener(
      () => _checker.update(_handle.text, current: _currentHandle),
    );
  }

  @override
  void dispose() {
    _checker.dispose();
    _name.dispose();
    _handle.dispose();
    _bio.dispose();
    _country.dispose();
    super.dispose();
  }

  void _init(UserProfile profile) {
    if (_initialized) return;
    _initialized = true;
    _currentHandle = profile.handle;
    _name.text = profile.displayName;
    _handle.text = profile.handle ?? '';
    _bio.text = profile.bio ?? '';
    final country = profile.country;
    _countryCode = isCountryCode(country) ? country : null;
    _country.text = profileCountryLabel(context, country) ?? '';
  }

  void _reset(UserProfile profile) {
    setState(() {
      _initialized = false;
      _avatarBytes = null;
      _bannerBytes = null;
      _error = null;
      _init(profile);
    });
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
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context).authErrorGeneric);
      }
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    if (!(_form.currentState?.validate() ?? false)) return;
    if (_checker.blocksSave) return;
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
              country: _countryCode ?? '',
              avatarBytes: _avatarBytes,
              bannerBytes: _bannerBytes,
            ),
          );
      ref.invalidate(myProfileProvider);
      if (!mounted) return;
      PsToast.success(context, l10n.profileSaved);
      // Dans le panneau des paramètres, on reste sur place.
      if (PaneScope.isEmbedded(context)) return;
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.profile);
      }
    } on ProfileException catch (e) {
      if (!mounted) return;
      setState(
        () => _error = switch (e.code) {
          ProfileErrorCode.usernameTaken => l10n.editHandleTaken,
          ProfileErrorCode.usernameReserved => l10n.editHandleReserved,
          ProfileErrorCode.usernameInvalid => l10n.fieldHandleInvalid,
          ProfileErrorCode.network => l10n.authErrorNetwork,
          _ => l10n.authErrorGeneric,
        },
      );
    } catch (_) {
      if (mounted) setState(() => _error = l10n.authErrorGeneric);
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
      glow: false,
      maxWidth: 1400,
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
        data: (data) {
          _init(data);
          return ProfileEditForm(
            formKey: _form,
            profile: data,
            name: _name,
            handle: _handle,
            bio: _bio,
            country: _country,
            countryCode: _countryCode,
            onCountry: (code) => setState(() => _countryCode = code),
            handleChecker: _checker,
            saving: _saving,
            error: _error,
            avatarBytes: _avatarBytes,
            bannerBytes: _bannerBytes,
            onPickAvatar: () => _pick(ProfileImageKind.avatar),
            onPickBanner: () => _pick(ProfileImageKind.banner),
            onSave: _save,
            onReset: () => _reset(data),
          );
        },
      ),
    );
  }
}
