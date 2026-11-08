import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Petits objets de boutique (sac, t-shirt, cintre, étincelle) qui flottent
/// et scintillent doucement en fond. Cycles entiers => boucle sans saut.
/// Partagé par l'écran de bienvenue et les écrans d'authentification.
class PsShopSparklePainter extends CustomPainter {
  const PsShopSparklePainter({required this.t, required this.color});

  /// Horloge 0..1 (boucle).
  final double t;

  /// Teinte des contours (mélangée avec du blanc).
  final Color color;

  // (x, y en fraction, phase, cycles, taille px, forme, rotation rad)
  static const _spots = <(double, double, double, int, double, int, double)>[
    (0.10, 0.16, 0.00, 1, 20, 0, -0.25), // sac
    (0.88, 0.12, 0.31, 1, 18, 1, 0.20), // t-shirt
    (0.18, 0.44, 0.62, 2, 9, 3, 0.0), // étincelle
    (0.92, 0.40, 0.15, 1, 20, 2, 0.15), // cintre
    (0.07, 0.68, 0.77, 1, 18, 1, -0.2),
    (0.84, 0.64, 0.48, 2, 10, 3, 0.0),
    (0.52, 0.07, 0.90, 2, 8, 3, 0.0),
    (0.28, 0.84, 0.25, 1, 20, 0, 0.2),
    (0.74, 0.86, 0.55, 1, 20, 2, -0.15),
  ];

  static Path _shape(int kind) {
    final p = Path();
    switch (kind) {
      case 0: // sac
        p.addRRect(
          RRect.fromLTRBR(.14, .36, .86, .94, const Radius.circular(.08)),
        );
        p.moveTo(.32, .36);
        p.cubicTo(.32, .04, .68, .04, .68, .36);
      case 1: // t-shirt
        p.moveTo(.35, .1);
        p.lineTo(.08, .28);
        p.lineTo(.22, .46);
        p.lineTo(.3, .40);
        p.lineTo(.3, .9);
        p.lineTo(.7, .9);
        p.lineTo(.7, .40);
        p.lineTo(.78, .46);
        p.lineTo(.92, .28);
        p.lineTo(.65, .1);
        p.quadraticBezierTo(.5, .28, .35, .1);
      case 2: // cintre
        p.moveTo(.5, .50);
        p.lineTo(.5, .38);
        p.cubicTo(.5, .18, .68, .18, .66, .32);
        p.moveTo(.5, .50);
        p.lineTo(.06, .82);
        p.lineTo(.94, .82);
        p.close();
      default: // étincelle à 4 branches
        p.moveTo(.5, 0);
        p.quadraticBezierTo(.5, .5, 1, .5);
        p.quadraticBezierTo(.5, .5, .5, 1);
        p.quadraticBezierTo(.5, .5, 0, .5);
        p.quadraticBezierTo(.5, .5, .5, 0);
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in _spots) {
      final k = 0.5 + 0.5 * math.sin((t * s.$4 + s.$3) * 2 * math.pi);
      final drift = math.sin((t * s.$4 + s.$3) * 2 * math.pi) * 5;
      final px = s.$5;
      final c = Offset(size.width * s.$1, size.height * s.$2 + drift);
      final filled = s.$6 == 3;
      final alpha = 0.10 + 0.22 * k;

      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(s.$7);
      canvas.scale(px, px);
      canvas.translate(-.5, -.5);
      final path = _shape(s.$6);
      if (filled) {
        canvas.drawPath(
          path,
          Paint()..color = Colors.white.withValues(alpha: .25 + .6 * k),
        );
      } else {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5 / px
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round
            ..color = Color.lerp(
              Colors.white,
              color,
              .45,
            )!.withValues(alpha: alpha + .1),
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(PsShopSparklePainter old) =>
      old.t != t || old.color != color;
}
