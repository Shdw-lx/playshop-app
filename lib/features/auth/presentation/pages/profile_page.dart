import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/security/session_controller.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProfile)),
      body: Padding(
        padding: const EdgeInsets.all(PsSpacing.xl),
        child: Center(
          child: session == SessionStatus.signedIn
              ? FilledButton(
                  onPressed: () =>
                      ref.read(sessionControllerProvider.notifier).signOut(),
                  child: Text(l10n.actionSignOut),
                )
              : FilledButton(
                  onPressed: () => context.push(AppRoutes.signIn),
                  child: Text(l10n.actionSignIn),
                ),
        ),
      ),
    );
  }
}
