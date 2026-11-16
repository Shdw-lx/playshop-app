import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/a11y/a11y.dart';

/// Fond sombre avec de petites poches de lumière qui dérivent lentement.
class PsGlowBackground extends StatefulWidget {
  const PsGlowBackground({super.key, required this.child});
  final Widget child;

  @override
  State<PsGlowBackground> createState() => _PsGlowBackgroundState();
}

class _PsGlowBackgroundState extends State<PsGlowBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (A11y.reduceMotion(context)) {
      // Version statique : les lueurs restent bien réparties, au milieu
      // de leur trajet, plutôt que collées aux coins.
      _c
        ..stop()
        ..value = 0.5;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: PsBrand.welcomeBackground),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(child: CustomPaint(painter: _GlowPainter(_c))),
          widget.child,
        ],
      ),
    );
  }
}

class _GlowPainter extends CustomPainter {
  _GlowPainter(this.t) : super(repaint: t);
  final Animation<double> t;

  void _glow(Canvas canvas, Offset c, double r, Color color, double alpha) {
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
        ).createShader(rect),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final v = Curves.easeInOut.transform(t.value);
    final w = size.width;
    final h = size.height;
    final r = math.min(math.max(w * .55, 180), 300).toDouble();

    _glow(
      canvas,
      Offset(w * (.08 + .12 * v), h * (.06 + .04 * v)),
      r,
      PsBrand.violet,
      .30,
    );
    _glow(
      canvas,
      Offset(w * (.98 - .10 * v), h * (.46 + .06 * v)),
      r * .8,
      PsBrand.blue,
      .16,
    );
    _glow(
      canvas,
      Offset(w * (.18 + .10 * v), h * (.96 - .05 * v)),
      r * .7,
      PsBrand.amber,
      .10,
    );
  }

  @override
  bool shouldRepaint(_GlowPainter old) => false;
}
