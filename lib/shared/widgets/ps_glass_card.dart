import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Carte « verre ». `blur` n'est à activer que pour les modales et les
/// barres (coûteux sur les téléphones milieu de gamme). `glow` = niveau néon.
class PsGlassCard extends StatelessWidget {
  const PsGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(PsSpacing.lg),
    this.radius = PsGlass.radiusCard,
    this.blur = false,
    this.glow = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool blur;
  final bool glow;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    final p = context.ps;

    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        color: PsGlass.fill,
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [PsColors.white12, PsColors.whiteClear],
          stops: [0, 0.35],
        ),
        border: Border.all(
          color: glow ? p.accent.withValues(alpha: 0.7) : PsGlass.border,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: shape,
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );

    if (blur) {
      surface = BackdropFilter(
        filter: ImageFilter.blur(sigmaX: PsGlass.blur, sigmaY: PsGlass.blur),
        child: surface,
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: [
          const BoxShadow(
            color: PsGlass.shadow,
            blurRadius: 28,
            offset: Offset(0, 10),
          ),
          if (glow)
            BoxShadow(
              color: PsGlass.haloViolet.withValues(alpha: 0.35),
              blurRadius: 24,
            ),
        ],
      ),
      child: ClipRRect(borderRadius: shape, child: surface),
    );
  }
}
