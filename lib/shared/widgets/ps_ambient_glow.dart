import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Lumière d'ambiance derrière un écran : grands halos flous, un bleu en
/// haut à droite, un violet profond à gauche, une pointe d'orange en bas.
/// Se place SOUS le contenu : `PsAmbientGlow(child: …)`.
class PsAmbientGlow extends StatelessWidget {
  const PsAmbientGlow({super.key, required this.child, this.intensity = 1});

  final Widget child;

  /// 0 à 1,5 : force de la lumière.
  final double intensity;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: RepaintBoundary(
                child: CustomPaint(painter: _GlowPainter(intensity)),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _GlowPainter extends CustomPainter {
  const _GlowPainter(this.k);
  final double k;

  void _glow(Canvas canvas, Offset c, double r, Color color, double alpha) {
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: (alpha * k).clamp(0, 1)),
            color.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = math.max(w, h) * .6;
    // Violet profond en haut et à gauche, orange chaud en bas à droite.
    _glow(canvas, Offset(w * .96, h * .03), r, PsBrand.violet, .40);
    _glow(canvas, Offset(w * .04, h * .35), r * .9, PsBrand.violet, .30);
    _glow(canvas, Offset(w * .98, h * .98), r * .85, PsBrand.amber, .26);
  }

  @override
  bool shouldRepaint(_GlowPainter old) => old.k != k;
}
