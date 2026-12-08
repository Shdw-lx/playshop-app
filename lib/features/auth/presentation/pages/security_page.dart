import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/data/sign_out_provider.dart';
import 'package:playshop_app/shared/widgets/pane_scope.dart';
import 'package:playshop_app/shared/widgets/ps_back_button.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Sessions et sécurité : pour l'instant, se déconnecter de tous les appareils.
class SecurityPage extends ConsumerStatefulWidget {
  const SecurityPage({super.key});

  @override
  ConsumerState<SecurityPage> createState() => _SecurityPageState();
}

class _SecurityPageState extends ConsumerState<SecurityPage> {
  bool _busy = false;

  void _close() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.settings);

  Future<void> _logoutAll() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF15123A),
        title: Text(
          l10n.securityLogoutAllConfirm,
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          l10n.securityLogoutAllBody,
          style: const TextStyle(color: PsBrand.bodyText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.collectionsCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              l10n.securityLogoutAllAction,
              style: const TextStyle(color: PsBrand.error),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final signOutAll = ref.read(signOutAllProvider);
    setState(() => _busy = true);
    try {
      // En cas de succès, la session se ferme et le routeur change d'écran.
      await signOutAll();
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      final offline = e is DioException && e.response == null;
      PsToast.error(
        context,
        offline ? l10n.errorNetwork : l10n.authErrorGeneric,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final embedded = PaneScope.isEmbedded(context);

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: PsGlowBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(8, 8, 16, 24),
                children: [
                  Row(
                    spacing: 8,
                    children: [
                      if (!embedded)
                        PsBackButton(
                          label: l10n.actionGoBack,
                          circled: true,
                          onPressed: _close,
                        )
                      else
                        const SizedBox(width: 8),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            l10n.settingsSecurity,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: PsBrand.fieldBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10,
                        children: [
                          Text(
                            l10n.securityLogoutAllTitle,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            l10n.securityLogoutAllBody,
                            style: const TextStyle(
                              fontSize: 13.5,
                              height: 1.4,
                              color: PsBrand.bodyText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          PsGradientButton(
                            label: l10n.securityLogoutAllAction,
                            onPressed: _busy ? null : _logoutAll,
                            expanded: true,
                            gradient: PsBrand.vivid,
                            pill: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
