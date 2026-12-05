import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';

///import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/auth/data/auth_providers.dart';
import 'package:playshop_app/features/auth/domain/auth_repository.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:playshop_app/features/auth/presentation/widgets/sign_up_form.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_scaffold.dart';

/// Inscription (maquette 06), sans « confirmer le mot de passe ».
class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _accepted = false;
  bool _showTermsError = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  // Pages légales pas encore construites.
  void _soon() {
    PsToast.info(context, AppLocalizations.of(context).commonComingSoon);
  }

  void _onAcceptedChanged(bool accepted) {
    setState(() {
      _accepted = accepted;
      _showTermsError = false;
    });
  }

  Future<void> _submit() async {
    if (_loading) return;
    final l10n = AppLocalizations.of(context);
    final valid = _form.currentState?.validate() ?? false;
    setState(() => _showTermsError = !_accepted);
    if (!valid || !_accepted) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    ///final target = afterAuthTarget(context);
    try {
      final tokens = await ref
          .read(authRepositoryProvider)
          .signUp(
            fullName: _name.text.trim(),
            email: _email.text.trim(),
            password: _password.text,
          );
      await ref
          .read(sessionControllerProvider.notifier)
          .signIn(
            accessToken: tokens.accessToken,
            refreshToken: tokens.refreshToken,
          );
      TextInput.finishAutofillContext();
      if (mounted) context.go('${AppRoutes.interests}?first=1');
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(
        () => _error = switch (error.code) {
          AuthErrorCode.emailTaken => l10n.authErrorEmailTaken,
          AuthErrorCode.network => l10n.authErrorNetwork,
          _ => l10n.authErrorGeneric,
        },
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = l10n.authErrorGeneric);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
    hero: true,
    child: SignUpForm(
      formKey: _form,
      nameController: _name,
      emailController: _email,
      passwordController: _password,
      accepted: _accepted,
      showTermsError: _showTermsError,
      loading: _loading,
      error: _error,
      onAcceptedChanged: _onAcceptedChanged,
      onLegalLinkTap: _soon,
      onSubmit: _submit,
      onSignIn: () =>
          context.pushReplacement(authRoute(context, AppRoutes.signIn)),
    ),
  );
}
