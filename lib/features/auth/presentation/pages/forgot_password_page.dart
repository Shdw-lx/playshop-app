import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/data/auth_providers.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:playshop_app/shared/utils/validators.dart';
import 'package:playshop_app/shared/widgets/ps_lock_illustration.dart';
import 'package:playshop_app/shared/widgets/ps_text_field.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_scaffold.dart';

/// Mot de passe oublié (maquette 07). Après l'envoi, la réponse est la même
/// que le compte existe ou non (on ne révèle pas quels e-mails sont inscrits).
class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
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
    try {
      await ref
          .read(authRepositoryProvider)
          .requestPasswordReset(email: _email.text.trim());
      if (!mounted) return;
      setState(() => _sent = true);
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

    return AuthScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: PsLockIllustration(size: 150)),
          const SizedBox(height: 20),
          AnimatedSwitcher(
            duration: PsDurations.screen,
            switchInCurve: Curves.easeOutCubic,
            child: _sent ? _sentView(l10n) : _formView(l10n),
          ),
          const SizedBox(height: 8),
          Center(
            child: AuthLink(
              label: l10n.authBackToSignIn,
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.signIn);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _formView(AppLocalizations l10n) {
    return Form(
      key: _form,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        key: const ValueKey('form'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.forgotTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            l10n.forgotBody,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14.5,
              height: 1.45,
              color: PsBrand.bodyText,
            ),
          ),
          const SizedBox(height: 24),
          PsTextField(
            controller: _email,
            hint: l10n.fieldEmailHint,
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            enabled: !_loading,
            onSubmitted: (_) => _submit(),
            validator: (v) => Validators.email(v)?.message(l10n),
          ),
          AuthErrorBanner(message: _error),
          const SizedBox(height: 16),
          AuthSubmitButton(
            label: l10n.forgotSend,
            onPressed: _submit,
            loading: _loading,
          ),
        ],
      ),
    );
  }

  Widget _sentView(AppLocalizations l10n) {
    return Column(
      key: const ValueKey('sent'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          header: true,
          child: Text(
            l10n.forgotSentTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.forgotSentBody,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14.5,
            height: 1.45,
            color: PsBrand.bodyText,
          ),
        ),
      ],
    );
  }
}
