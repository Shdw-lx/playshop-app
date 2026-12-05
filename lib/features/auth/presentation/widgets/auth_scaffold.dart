import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/ps_assets.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_form_column.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_hero_panel.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:playshop_app/shared/widgets/pane_scope.dart';
import 'package:playshop_app/shared/widgets/ps_auth_background.dart';
import 'package:playshop_app/shared/widgets/ps_brand_header.dart';
import 'package:playshop_app/shared/widgets/ps_floating_object.dart';
import 'package:playshop_app/shared/widgets/ps_glow_panel.dart';

/// Indique aux formulaires si la colonne d'accueil (logo + panier) est
/// affichée à côté d'eux : ils n'ont alors plus besoin de leur propre logo.
class AuthSplitScope extends InheritedWidget {
  const AuthSplitScope({super.key, required this.split, required super.child});

  final bool split;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AuthSplitScope>()?.split ??
      false;

  @override
  bool updateShouldNotify(AuthSplitScope old) => old.split != split;
}

/// Logo en tête d'un formulaire, masqué quand la colonne d'accueil l'affiche.
class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({super.key, this.gap = 28});

  final double gap;

  @override
  Widget build(BuildContext context) {
    if (AuthSplitScope.of(context)) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Center(child: PsBrandHeader()),
        SizedBox(height: gap),
      ],
    );
  }
}

/// Squelette commun : fond animé, contenu centré, défilement quand le clavier
/// s'ouvre, bouton retour optionnel (masqué dans un panneau des Paramètres).
/// Dès 700 px le formulaire est dans un panneau lumineux ([glow]) ; avec
/// [hero], dès 960 px, l'écran se coupe en deux colonnes pleine hauteur :
/// accueil à gauche, formulaire à droite (maquettes 05 et 06).
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.child,
    this.showBack = true,
    this.maxWidth = 400,
    this.wave = true,
    this.glow = true,
    this.hero = false,
  });

  final Widget child;
  final bool showBack;
  final double maxWidth;
  final bool wave;
  final bool glow;
  final bool hero;

  static const _wideFrom = 700.0;
  static const _splitFrom = 700.0;
  static const _panelPadding = 40.0;
  static const _framedContent = 500.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final back = showBack && !PaneScope.isEmbedded(context);

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: LayoutBuilder(
        builder: (context, c) {
          final framed = glow && c.maxWidth >= _wideFrom;
          final split = hero && glow && c.maxWidth >= _splitFrom;
          if (split) return SafeArea(child: _split(c, back, l10n));

          final inset = MediaQuery.paddingOf(context).vertical;
          return PsAuthBackground(
            wave: wave,
            child: SafeArea(
              child: _stacked(
                math.max(0, c.maxHeight - inset),
                framed,
                back,
                l10n,
              ),
            ),
          );
        },
      ),
    );
  }

  /// Deux colonnes bord à bord et pleine hauteur ; objets 3D qui flottent
  /// autour de la jonction.
  /// Colonne d'accueil pleine hauteur, qui passe derrière le panneau du
  /// formulaire (coins gauches arrondis) ; objets 3D autour de la jonction.
  Widget _split(BoxConstraints c, bool back, AppLocalizations l10n) {
    final seam = c.maxWidth * 5 / 11;
    return AuthSplitScope(
      split: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: seam + AuthFormColumn.radius,
            child: const AuthHeroPanel(rightInset: AuthFormColumn.radius),
          ),
          Positioned(
            left: seam,
            right: 0,
            top: 0,
            bottom: 0,
            child: AuthFormColumn(
              back: back,
              backLabel: l10n.actionGoBack,
              child: child,
            ),
          ),
          const Positioned(
            top: 24,
            right: 24,
            child: PsFloatingObject(asset: PsAssets.floatingBag, size: 78),
          ),
          const Positioned(
            bottom: 28,
            right: 28,
            child: PsFloatingObject(
              asset: PsAssets.floatingGift,
              size: 70,
              phase: .35,
            ),
          ),
          Positioned(
            left: seam - 31,
            bottom: 70,
            child: const PsFloatingObject(
              asset: PsAssets.floatingTag,
              size: 62,
              phase: .7,
            ),
          ),
        ],
      ),
    );
  }

  /// Une seule colonne : panneau lumineux dès 700 px, sinon formulaire nu.
  Widget _stacked(
    double height,
    bool framed,
    bool back,
    AppLocalizations l10n,
  ) {
    const padding = EdgeInsets.all(_panelPadding);
    final width = framed
        ? math.max(maxWidth, _framedContent) + _panelPadding * 2
        : maxWidth;

    return Stack(
      fit: StackFit.expand,
      children: [
        AuthSplitScope(
          split: false,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: math.max(0, height - 32)),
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
                      framed
                          ? PsGlowPanel(padding: padding, child: child)
                          : child,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (hero)
          const Positioned(
            top: 6,
            right: 10,
            child: PsFloatingObject(asset: PsAssets.floatingBag, size: 50),
          ),
      ],
    );
  }
}
