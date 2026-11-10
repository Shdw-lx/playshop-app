import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:playshop_app/shared/utils/validators.dart';
import 'package:playshop_app/shared/widgets/ps_brand_header.dart';
import 'package:playshop_app/shared/widgets/ps_text_field.dart';

/// Form presentation for account creation. Submission and auth state are owned
/// by the page; this widget owns only the form controls and their layout.
class SignUpForm extends StatefulWidget {
  const SignUpForm({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.accepted,
    required this.showTermsError,
    required this.loading,
    required this.error,
    required this.onAcceptedChanged,
    required this.onLegalLinkTap,
    required this.onSubmit,
    required this.onSignIn,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final bool accepted;
  final bool showTermsError;
  final bool loading;
  final String? error;
  final ValueChanged<bool> onAcceptedChanged;
  final VoidCallback onLegalLinkTap;
  final VoidCallback onSubmit;
  final VoidCallback onSignIn;

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  late final _termsTap = TapGestureRecognizer()..onTap = widget.onLegalLinkTap;
  late final _privacyTap = TapGestureRecognizer()
    ..onTap = widget.onLegalLinkTap;

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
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

    return AutofillGroup(
      child: Form(
        key: widget.formKey,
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
              controller: widget.nameController,
              hint: l10n.fieldFullNameHint,
              icon: Icons.person_outline_rounded,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              enabled: !widget.loading,
              validator: (value) => Validators.required(value)?.message(l10n),
            ),
            const SizedBox(height: 14),
            PsTextField(
              controller: widget.emailController,
              hint: l10n.fieldEmailHint,
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              enabled: !widget.loading,
              validator: (value) => Validators.email(value)?.message(l10n),
            ),
            const SizedBox(height: 14),
            PsTextField(
              controller: widget.passwordController,
              hint: l10n.fieldPasswordHint,
              icon: Icons.lock_outline_rounded,
              obscure: true,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.newPassword],
              enabled: !widget.loading,
              showLabel: l10n.actionShowPassword,
              hideLabel: l10n.actionHidePassword,
              onSubmitted: (_) => widget.onSubmit(),
              validator: (value) {
                final required = Validators.required(value);
                if (required != null) return required.message(l10n);
                return value!.length < 8 ? l10n.fieldPasswordTooShort : null;
              },
            ),
            const SizedBox(height: 6),
            AuthCheckbox(
              value: widget.accepted,
              hasError: widget.showTermsError && !widget.accepted,
              onChanged: widget.onAcceptedChanged,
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
            if (widget.showTermsError && !widget.accepted)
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
            AuthErrorBanner(message: widget.error),
            const SizedBox(height: 16),
            AuthSubmitButton(
              label: l10n.authSignUpSubmit,
              onPressed: widget.onSubmit,
              loading: widget.loading,
            ),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${l10n.authHaveAccount} ',
                  style: const TextStyle(fontSize: 14, color: PsBrand.bodyText),
                ),
                AuthLink(
                  label: l10n.authSignInLink,
                  onPressed: widget.onSignIn,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
