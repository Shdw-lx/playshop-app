import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:playshop_app/shared/widgets/ps_auth_background.dart';
import 'package:playshop_app/shared/widgets/ps_brand_header.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';

/// Onglet « Profil » pour un visiteur : invitation à se connecter.
class ProfileGuestView extends StatelessWidget {
  const ProfileGuestView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    String withFrom(String path) => Uri(
      path: path,
      queryParameters: {'from': AppRoutes.profile},
    ).toString();

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: PsAuthBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: 8,
                left: 12,
                child: AuthBackButton(label: l10n.actionGoBack),
              ),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 320),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(child: PsBrandHeader(logoHeight: 84)),
                        const SizedBox(height: 28),
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.profileGuestTitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.profileGuestBody,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14.5,
                            height: 1.45,
                            color: PsBrand.bodyText,
                          ),
                        ),
                        const SizedBox(height: 28),
                        PsGradientButton(
                          label: l10n.authSignInSubmit,
                          onPressed: () =>
                              context.push(withFrom(AppRoutes.signIn)),
                          expanded: true,
                          gradient: PsBrand.vivid,
                          pill: true,
                          trailingIcon: Icons.arrow_forward_rounded,
                        ),
                        const SizedBox(height: 6),
                        Center(
                          child: AuthLink(
                            label: l10n.actionCreateAccount,
                            onPressed: () =>
                                context.push(withFrom(AppRoutes.signUp)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
