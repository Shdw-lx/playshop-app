import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/shared/widgets/ps_button.dart';
import 'package:playshop_app/shared/widgets/ps_sheet.dart';

/// À appeler avant une action réservée aux comptes (aimer, commenter,
/// commander…). Renvoie `true` si l'utilisateur est connecté. Sinon, ouvre une
/// fenêtre qui propose de se connecter / créer un compte, puis renvoie `false` :
/// après la connexion, le routeur le ramène sur la page d'origine et il
/// refait son action.
///
///   onPressed: () async {
///     if (!await requireSignedIn(context, ref)) return;
///     // … l'action (like, commentaire, commande)
///   }
Future<bool> requireSignedIn(BuildContext context, WidgetRef ref) async {
  if (ref.read(sessionControllerProvider) == SessionStatus.signedIn) {
    return true;
  }
  final router = GoRouter.of(context);
  final from = GoRouterState.of(context).uri.toString();

  String withFrom(String path) =>
      Uri(path: path, queryParameters: {'from': from}).toString();

  await showPsSheet<void>(
    context,
    builder: (sheetContext) => _SignInSheet(
      onSignIn: () {
        Navigator.of(sheetContext).pop();
        router.push(withFrom(AppRoutes.signIn));
      },
      onSignUp: () {
        Navigator.of(sheetContext).pop();
        router.push(withFrom(AppRoutes.signUp));
      },
      onLater: () => Navigator.of(sheetContext).pop(),
    ),
  );
  return false;
}

class _SignInSheet extends StatelessWidget {
  const _SignInSheet({
    required this.onSignIn,
    required this.onSignUp,
    required this.onLater,
  });

  final VoidCallback onSignIn;
  final VoidCallback onSignUp;
  final VoidCallback onLater;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.gateTitle,
              textAlign: TextAlign.center,
              style: PsText.section.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: p.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: p.accent.withValues(alpha: .30),
              ),
              child: Icon(
                Icons.person_outline_rounded,
                size: 28,
                color: p.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.gateBody,
            textAlign: TextAlign.center,
            style: PsText.body.copyWith(color: const Color(0xFFCBD5E1)),
          ),
          const SizedBox(height: 22),
          PsButton(label: l10n.authSignInSubmit, onPressed: onSignIn),
          const SizedBox(height: 10),
          _GlassButton(label: l10n.actionCreateAccount, onTap: onSignUp),
          const SizedBox(height: 2),
          TextButton(
            onPressed: onLater,
            style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
            child: Text(
              l10n.gateLater,
              style: PsText.caption.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: p.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    return Semantics(
      button: true,
      child: Material(
        color: const Color(0x8C1A1A22), // rgba(26,26,34,.55)
        shape: const StadiumBorder(
          side: BorderSide(color: Color(0x1FFFFFFF)), // blanc .12
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Center(
              child: Text(
                label,
                style: PsText.button.copyWith(color: p.textPrimary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
