import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/config/app_config.dart';
import 'package:playshop_app/core/security/session_controller.dart';

class AuthPage extends ConsumerWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final config = ref.watch(appConfigProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.actionSignIn)),
      body: Padding(
        padding: const EdgeInsets.all(PsSpacing.xl),
        child: Center(
          // TODO(étape 2) : vraie connexion/inscription. Ce bouton n'existe
          // qu'hors production, pour tester la navigation et la garde d'accès.
          child: config.isProd
              ? const SizedBox.shrink()
              : FilledButton(
                  onPressed: () => ref
                      .read(sessionControllerProvider.notifier)
                      .signIn(accessToken: 'dev-token'),
                  child: Text(l10n.signInDevButton),
                ),
        ),
      ),
    );
  }
}
