import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:playshop_app/shared/widgets/ps_backdrop_image.dart';

/// Panneau du formulaire (maquettes 05 et 06) : coins gauches arrondis, posé
/// devant la colonne d'accueil, fond de vagues sous un voile vitré et fin
/// liseré lumineux sur la courbe. Le formulaire est centré et défile si la
/// fenêtre est basse.
class AuthFormColumn extends StatelessWidget {
  const AuthFormColumn({
    super.key,
    required this.child,
    required this.back,
    required this.backLabel,
  });

  final Widget child;
  final bool back;
  final String backLabel;

  /// Rayon des coins gauches : la colonne d'accueil passe derrière.
  static const radius = 40.0;
  static const _rim = 1.5;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: _rim),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.horizontal(
          left: Radius.circular(radius),
        ),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xCC9314FD), Color(0x992C94FE)],
        ),
        boxShadow: [
          BoxShadow(
            color: PsBrand.vividStart.withValues(alpha: .28),
            blurRadius: 32,
            offset: const Offset(-6, 0),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.horizontal(
          left: Radius.circular(radius - _rim),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const PsBackdropImage(variant: 4, dim: .55),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xCC15113A), Color(0xD90D0A26)],
                ),
              ),
            ),
            LayoutBuilder(
              builder: (context, c) {
                final pad = c.maxWidth < 480 ? 24.0 : 44.0;
                return Stack(
                  children: [
                    SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.fromLTRB(pad, 64, pad, 32),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: math.max(0, c.maxHeight - 96),
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 440),
                            child: child,
                          ),
                        ),
                      ),
                    ),
                    if (back)
                      Positioned(
                        top: 16,
                        left: 28,
                        child: AuthBackButton(label: backLabel),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
