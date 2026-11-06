import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/auth/data/auth_providers.dart';
import 'package:playshop_app/features/auth/domain/auth_repository.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:playshop_app/shared/utils/validators.dart';
import 'package:playshop_app/shared/widgets/ps_brand_header.dart';
import 'package:playshop_app/shared/widgets/ps_text_field.dart';

/// Inscription (maquette 06), sans « confirmer le mot de passe ».
class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  static const _minPassword = 8;

  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  late final _termsTap = TapGestureRecognizer()..onTap = _soon;
  late final _privacyTap = TapGestureRecognizer()..onTap = _soon;

  bool _accepted = false;
  bool _showTermsError = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  // Pages légales pas encore construites.
  void _soon() {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).commonComingSoon)),
      );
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
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(
        () => _error = switch (e.code) {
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const small = TextStyle(fontSize: 13, height: 1.4, color: Colors.white);
    final linkStyle = small.copyWith(
      color: PsBrand.link,
      decoration: TextDecoration.underline,
      decorationColor: PsBrand.link,
    );

    return AuthScaffold(
      child: AutofillGroup(
        child: Form(
          key: _form,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: PsBrandHeader()),
              const SizedBox(height: 24),
              Semantics(
                header: true,
                child: Text(
                  l10n.signUpTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.signUpSubtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: PsBrand.bodyText),
              ),
              const SizedBox(height: 24),
              PsTextField(
                controller: _name,
                hint: l10n.fieldFullNameHint,
                icon: Icons.person_outline_rounded,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                enabled: !_loading,
                validator: (v) => Validators.required(v)?.message(l10n),
              ),
              const SizedBox(height: 14),
              PsTextField(
                controller: _email,
                hint: l10n.fieldEmailHint,
                icon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                enabled: !_loading,
                validator: (v) => Validators.email(v)?.message(l10n),
              ),
              const SizedBox(height: 14),
              PsTextField(
                controller: _password,
                hint: l10n.fieldPasswordHint,
                icon: Icons.lock_outline_rounded,
                obscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                enabled: !_loading,
                showLabel: l10n.actionShowPassword,
                hideLabel: l10n.actionHidePassword,
                onSubmitted: (_) => _submit(),
                validator: (v) {
                  final r = Validators.required(v);
                  if (r != null) return r.message(l10n);
                  return (v!.length < _minPassword)
                      ? l10n.fieldPasswordTooShort
                      : null;
                },
              ),
              const SizedBox(height: 6),
              AuthCheckbox(
                value: _accepted,
                hasError: _showTermsError && !_accepted,
                onChanged: (v) => setState(() {
                  _accepted = v;
                  _showTermsError = false;
                }),
                child: Text.rich(
                  TextSpan(
                    style: small,
                    children: [
                      TextSpan(text: l10n.authAcceptPrefix),
                      TextSpan(
                        text: l10n.authTermsLink,
                        style: linkStyle,
                        recognizer: _termsTap,
                      ),
                      TextSpan(text: l10n.authAcceptMiddle),
                      TextSpan(
                        text: l10n.authPrivacyLink,
                        style: linkStyle,
                        recognizer: _privacyTap,
                      ),
                      const TextSpan(text: '.'),
                    ],
                  ),
                ),
              ),
              if (_showTermsError && !_accepted)
                Padding(
                  padding: const EdgeInsets.only(left: 32, bottom: 4),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.authTermsRequired,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: PsBrand.error,
                      ),
                    ),
                  ),
                ),
              AuthErrorBanner(message: _error),
              const SizedBox(height: 16),
              AuthSubmitButton(
                label: l10n.authSignUpSubmit,
                onPressed: _submit,
                loading: _loading,
              ),
              const SizedBox(height: 18),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${l10n.authHaveAccount} ',
                    style: const TextStyle(
                      fontSize: 14,
                      color: PsBrand.bodyText,
                    ),
                  ),
                  AuthLink(
                    label: l10n.authSignInLink,
                    onPressed: () => context.pushReplacement(
                      authRoute(context, AppRoutes.signIn),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
