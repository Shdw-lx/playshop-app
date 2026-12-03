import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_auth_background.dart';
import 'package:playshop_app/shared/widgets/ps_glow_panel.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';
import 'package:playshop_app/shared/widgets/ps_back_button.dart';
import 'package:playshop_app/shared/widgets/pane_scope.dart';

/// Squelette commun : fond animé, contenu centré, défilement quand le clavier
/// s'ouvre, bouton retour optionnel (masqué dans un panneau des Paramètres).
/// Sur grand écran, le formulaire est dans un panneau lumineux ([glow]).
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.child,
    this.showBack = true,
    this.maxWidth = 400,
    this.wave = true,
    this.glow = true,
  });

  final Widget child;
  final bool showBack;
  final double maxWidth;
  final bool wave;
  final bool glow;

  static const _wideFrom = 700.0;
  static const _panelPadding = 40.0; // était 32
  static const _framedContent = 500.0; // nouveau : largeur du formulaire

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final back = showBack && !PaneScope.isEmbedded(context);

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: PsAuthBackground(
        wave: wave,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) {
              final framed = glow && c.maxWidth >= _wideFrom;
              final width = framed
                  ? math.max(maxWidth, _framedContent) + _panelPadding * 2
                  : maxWidth;

              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(0, c.maxHeight - 32),
                  ),
                  child: Align(
                    alignment: framed ? Alignment.center : Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: width),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (back)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: AuthBackButton(label: l10n.actionGoBack),
                            )
                          else
                            const SizedBox(height: 44),
                          if (framed)
                            PsGlowPanel(
                              padding: const EdgeInsets.all(_panelPadding),
                              child: child,
                            )
                          else
                            child,
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Bouton retour rond « verre dépoli » (maquettes).
/// Bouton retour des écrans d'authentification (voir PsBackButton).
class AuthBackButton extends StatelessWidget {
  const AuthBackButton({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return PsBackButton(
      label: label,
      onPressed: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRoutes.feed);
        }
      },
    );
  }
}

/// Lien texte violet (zone tactile ≥ 44 px de haut).
class AuthLink extends StatelessWidget {
  const AuthLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.fontSize = 14,
  });

  final String label;
  final VoidCallback onPressed;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  color: PsBrand.link,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Case à cocher aux couleurs de la maquette (coin arrondi, coche en dégradé).
class AuthCheckbox extends StatelessWidget {
  const AuthCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    required this.child,
    this.hasError = false,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget child;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: value,
      inMutuallyExclusiveGroup: false,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => onChanged(!value),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              AnimatedContainer(
                duration: PsDurations.icon,
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  gradient: value ? PsBrand.vivid : null,
                  border: value
                      ? null
                      : Border.all(
                          color: hasError
                              ? PsBrand.error
                              : PsBrand.fieldHint.withValues(alpha: .7),
                          width: 1.6,
                        ),
                ),
                child: value
                    ? const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: Colors.white,
                      )
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

/// Séparateur « — ou — ».
class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    const line = Expanded(
      child: Divider(color: PsBrand.fieldBorder, thickness: 1, height: 1),
    );
    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: PsBrand.fieldHint),
          ),
        ),
        line,
      ],
    );
  }
}

/// Message d'erreur du formulaire (annoncé par les lecteurs d'écran).
class AuthErrorBanner extends StatelessWidget {
  const AuthErrorBanner({super.key, required this.message});
  final String? message;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: PsDurations.panel,
      alignment: Alignment.topCenter,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: PsBrand.error.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: PsBrand.error.withValues(alpha: .5),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 20,
                        color: PsBrand.error,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          message!,
                          style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.35,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

/// Bouton « Continuer avec Google ». Le « G » est une approximation : à
/// remplacer par le logo officiel (assets/brand/google_g.svg) avant la prod.
class AuthGoogleButton extends StatelessWidget {
  const AuthGoogleButton({
    super.key,
    required this.label,
    required this.onPressed,
  });
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: PsBrand.fieldFill,
        shape: const StadiumBorder(
          side: BorderSide(color: PsBrand.fieldBorder),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (r) => const SweepGradient(
                    colors: [
                      Color(0xFF4285F4),
                      Color(0xFF34A853),
                      Color(0xFFFBBC05),
                      Color(0xFFEA4335),
                      Color(0xFF4285F4),
                    ],
                    stops: [0, .30, .52, .78, 1],
                  ).createShader(r),
                  child: const Text(
                    'G',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 12),
                ExcludeSemantics(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bouton principal de marque avec état « chargement » (évite les doubles
/// envois) : pendant l'attente, le libellé laisse place à une roue.
class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.loading,
    this.showArrow = true,
  });

  final String label;
  final VoidCallback onPressed;
  final bool loading;
  final bool showArrow;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        PsGradientButton(
          label: loading ? ' ' : label,
          onPressed: loading ? null : onPressed,
          expanded: true,
          gradient: PsBrand.vivid,
          pill: true,
          trailingIcon: (showArrow && !loading)
              ? Icons.arrow_forward_rounded
              : null,
        ),
        if (loading)
          const IgnorePointer(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white,
              ),
            ),
          ),
      ],
    );
  }
}

/// Chemin d'une page d'authentification en conservant `from`
/// (la page à retrouver après la connexion).

String authRoute(BuildContext context, String path) {
  final from = GoRouterState.of(context).uri.queryParameters['from'];
  return Uri(
    path: path,
    queryParameters: from == null ? null : {'from': from},
  ).toString();
}
