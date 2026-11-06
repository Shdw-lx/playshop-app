import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';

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

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: const BoxConstraints(maxWidth: 480),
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
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      decoration: const BoxDecoration(
        color: Color(0xFF110D2A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: PsBrand.fieldBorder)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: PsBrand.fieldBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Semantics(
            header: true,
            child: Text(
              l10n.gateTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.gateBody,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14.5,
              height: 1.45,
              color: PsBrand.bodyText,
            ),
          ),
          const SizedBox(height: 22),
          PsGradientButton(
            label: l10n.authSignInSubmit,
            onPressed: onSignIn,
            expanded: true,
            gradient: PsBrand.vivid,
            pill: true,
            trailingIcon: Icons.arrow_forward_rounded,
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AuthLink(label: l10n.actionCreateAccount, onPressed: onSignUp),
              const Text('·', style: TextStyle(color: PsBrand.fieldHint)),
              AuthLink(label: l10n.gateLater, onPressed: onLater),
            ],
          ),
        ],
      ),
    );
  }
}
