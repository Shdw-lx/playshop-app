import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Grillage oblique dessiné sur TOUT l'écran. Il apparaît progressivement entre
/// [fadeStart] et [fadeEnd] (fractions de la hauteur) ; les points lumineux, aux
/// croisements des lignes, suivent exactement le même fondu.
class LatticePainter extends CustomPainter {
  LatticePainter({
    required this.time,
    required this.lineColor,
    required this.glowColor,
    this.spacing = 28,
    this.sparkleEvery = 6, // 1 croisement sur N scintille
    this.fadeStart = 0.66,
    this.fadeEnd = 0.92,
    this.animate = true,
  }) : super(repaint: time);

  final Animation<double> time;
  final Color lineColor;
  final Color glowColor;
  final double spacing;
  final int sparkleEvery;
  final double fadeStart;
  final double fadeEnd;
  final bool animate;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final w = size.width, h = size.height, s = spacing;
    final y0 = h * fadeStart, y1 = h * fadeEnd;

    // Fondu des lignes : dégradé vertical porté par le pinceau lui-même.
    final line = Paint()
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke
      ..shader = ui.Gradient.linear(Offset(0, y0), Offset(0, y1), [
        lineColor.withValues(alpha: 0),
        lineColor,
      ]);

    final mMax = ((w + h) / s).ceil();
    final nMin = -(h / s).ceil();
    final nMax = (w / s).ceil();

    // x + y = m*s  et  x - y = n*s ; on ne dessine que sous y0.
    for (var m = 0; m <= mMax; m++) {
      canvas.drawLine(Offset(m * s - y0, y0), Offset(m * s - h, h), line);
    }
    for (var n = nMin; n <= nMax; n++) {
      canvas.drawLine(Offset(n * s + y0, y0), Offset(n * s + h, h), line);
    }

    final glow = Paint()
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    final core = Paint();

    for (var m = 0; m <= mMax; m++) {
      for (var n = nMin; n <= nMax; n++) {
        final x = (m + n) * s / 2;
        final y = (m - n) * s / 2;
        if (x < 0 || x > w || y < y0 || y > h) continue;

        // Même fondu que les lignes (lissé).
        final t = ((y - y0) / (y1 - y0)).clamp(0.0, 1.0);
        final fade = t * t * (3 - 2 * t);
        if (fade < 0.2) continue;

        final hash = ((m * 73856093) ^ (n * 19349663)) & 0x7fffffff;
        if (hash % sparkleEvery != 0) continue;

        final phase = (hash & 0xff) / 255;
        final cycles = (hash >> 8) % 3 + 1; // entier : boucle sans saut
        final b = animate
            ? math
                  .pow(
                    0.5 +
                        0.5 *
                            math.sin(
                              2 * math.pi * (cycles * time.value + phase),
                            ),
                    10,
                  )
                  .toDouble()
            : (hash % 2 == 0 ? 0.6 : 0.0);
        final a = b * fade;
        if (a < 0.04) continue;

        glow.color = glowColor.withValues(alpha: 0.8 * a);
        canvas.drawCircle(Offset(x, y), 2 + 5 * a, glow);
        core.color = Colors.white.withValues(alpha: a);
        canvas.drawCircle(Offset(x, y), 1.6, core);
      }
    }
  }

  @override
  bool shouldRepaint(LatticePainter old) =>
      old.lineColor != lineColor ||
      old.glowColor != glowColor ||
      old.spacing != spacing ||
      old.fadeStart != fadeStart ||
      old.fadeEnd != fadeEnd ||
      old.animate != animate;
}
