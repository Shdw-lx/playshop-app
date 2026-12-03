import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Panneau sans bordure, fond dégradé et deux lumières (violette en haut à
/// gauche, bleue en bas à droite). Sert aux formulaires sur grand écran.
class PsGlowPanel extends StatelessWidget {
  const PsGlowPanel({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(28);

    Widget glow(Alignment at, Color color) => Positioned.fill(
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: RadialGradient(
              center: at,
              radius: 1.1,
              colors: [color.withValues(alpha: .26), Colors.transparent],
            ),
          ),
        ),
      ),
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A1250), Color(0xFF0D0A30)],
        ),
      ),
      child: Stack(
        children: [
          Padding(padding: padding, child: child),
          glow(Alignment.topLeft, PsBrand.violet),
          glow(Alignment.bottomRight, PsBrand.link),
        ],
      ),
    );
  }
}
