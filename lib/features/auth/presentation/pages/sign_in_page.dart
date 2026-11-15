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
import 'package:playshop_app/shared/widgets/ps_waving_hand.dart';
import 'package:playshop_app/app/router/auth_navigation.dart';

/// Connexion (maquette 05). Sans Facebook ni Apple : seul Google est proposé.
class SignInPage extends ConsumerStatefulWidget {
  const SignInPage({super.key});

  @override
  ConsumerState<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends ConsumerState<SignInPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _remember = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    final l10n = AppLocalizations.of(context);
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final target = afterAuthTarget(context);
    try {
      final tokens = await ref
          .read(authRepositoryProvider)
          .signIn(
            email: _email.text.trim(),
            password: _password.text,
            rememberMe: _remember,
          );
      await ref
          .read(sessionControllerProvider.notifier)
          .signIn(
            accessToken: tokens.accessToken,
            refreshToken: tokens.refreshToken,
          );
      TextInput.finishAutofillContext();
      if (mounted) context.go(target);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = _messageFor(e.code, l10n));
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = l10n.authErrorGeneric);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _messageFor(AuthErrorCode code, AppLocalizations l10n) =>
      switch (code) {
        AuthErrorCode.invalidCredentials => l10n.authErrorInvalidCredentials,
        AuthErrorCode.network => l10n.authErrorNetwork,
        _ => l10n.authErrorGeneric,
      };

  void _soon() {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).commonComingSoon)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AuthScaffold(
      child: AutofillGroup(
        child: Form(
          key: _form,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(child: PsBrandHeader()),
              const SizedBox(height: 28),
              Semantics(
                header: true,
                label: l10n.signInTitle,
                child: ExcludeSemantics(
                  child: Text.rich(
                    TextSpan(
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                      children: [
                        TextSpan(text: '${l10n.signInTitle} '),
                        const WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: PsWavingHand(),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.signInSubtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15, color: PsBrand.bodyText),
              ),
              const SizedBox(height: 28),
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
                autofillHints: const [AutofillHints.password],
                enabled: !_loading,
                showLabel: l10n.actionShowPassword,
                hideLabel: l10n.actionHidePassword,
                onSubmitted: (_) => _submit(),
                validator: (v) => Validators.required(v)?.message(l10n),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: AuthCheckbox(
                      value: _remember,
                      onChanged: (v) => setState(() => _remember = v),
                      child: Text(
                        l10n.authRememberMe,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  AuthLink(
                    label: l10n.authForgotPasswordLink,
                    fontSize: 13.5,
                    onPressed: () => context.push(AppRoutes.forgotPassword),
                  ),
                ],
              ),
              AuthErrorBanner(message: _error),
              const SizedBox(height: 16),
              AuthSubmitButton(
                label: l10n.authSignInSubmit,
                onPressed: _submit,
                loading: _loading,
              ),
              const SizedBox(height: 22),
              AuthDivider(label: l10n.authOr),
              const SizedBox(height: 22),
              AuthGoogleButton(
                label: l10n.authContinueWithGoogle,
                onPressed: _soon,
              ),
              const SizedBox(height: 22),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${l10n.authNoAccountYet} ',
                    style: const TextStyle(
                      fontSize: 14,
                      color: PsBrand.bodyText,
                    ),
                  ),
                  AuthLink(
                    label: l10n.authSignUpLink,
                    onPressed: () => context.pushReplacement(
                      authRoute(context, AppRoutes.signUp),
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
