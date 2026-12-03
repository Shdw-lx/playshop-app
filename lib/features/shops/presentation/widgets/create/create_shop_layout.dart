import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:playshop_app/features/shops/presentation/widgets/create/create_shop_header.dart';
import 'package:playshop_app/shared/widgets/ps_auth_background.dart';

/// Cadre de l'écran de création : barre du haut, étapes, contenu animé,
/// bouton du bas.
class CreateShopLayout extends StatelessWidget {
  const CreateShopLayout({
    super.key,
    required this.step,
    required this.steps,
    required this.forward,
    required this.saving,
    required this.error,
    required this.onBack,
    required this.onNext,
    required this.child,
  });

  final int step;
  final int steps;
  final bool forward;
  final bool saving;
  final String? error;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final last = step == steps - 1;

    return PopScope(
      canPop: false, // `onBack` décide : étape précédente, ou fenêtre de sortie
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack();
      },
      child: Scaffold(
        backgroundColor: PsBrand.welcomeBackgroundMid,
        body: PsAuthBackground(
          wave: false,
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  children: [
                    CreateShopTopBar(
                      title: l10n.createShopTitle,
                      backLabel: l10n.actionGoBack,
                      onBack: onBack,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: CreateShopStepper(
                        step: step,
                        total: steps,
                        label: l10n.createShopStep(step + 1, steps),
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                        child: AnimatedSwitcher(
                          duration: reduce ? Duration.zero : PsDurations.screen,
                          transitionBuilder: (child, anim) => FadeTransition(
                            opacity: anim,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: Offset(forward ? .06 : -.06, 0),
                                end: Offset.zero,
                              ).animate(anim),
                              child: child,
                            ),
                          ),
                          child: KeyedSubtree(
                            key: ValueKey(step),
                            child: child,
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AuthErrorBanner(message: error),
                          AuthSubmitButton(
                            label: last
                                ? l10n.createShopSubmit
                                : l10n.actionContinue,
                            onPressed: onNext,
                            loading: saving,
                            showArrow: !last,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
