import 'dart:math' as math;

import 'package:flutter/material.dart';

enum SplashGlyph { bag, tee, hanger }

/// Silhouettes en traits fins (repère 24x24), très discrètes.
class GlyphPainter extends CustomPainter {
  const GlyphPainter(this.glyph, this.color);
  final SplashGlyph glyph;
  final Color color;

  Path _path() {
    switch (glyph) {
      case SplashGlyph.bag:
        return Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(5, 8, 14, 13),
              const Radius.circular(2),
            ),
          )
          ..moveTo(9, 8)
          ..lineTo(9, 6.5)
          ..arcToPoint(const Offset(15, 6.5), radius: const Radius.circular(3))
          ..lineTo(15, 8);
      case SplashGlyph.tee:
        return Path()
          ..moveTo(8, 3)
          ..lineTo(3, 6.5)
          ..lineTo(5.5, 10)
          ..lineTo(8, 8.5)
          ..lineTo(8, 21)
          ..lineTo(16, 21)
          ..lineTo(16, 8.5)
          ..lineTo(18.5, 10)
          ..lineTo(21, 6.5)
          ..lineTo(16, 3)
          ..cubicTo(15.5, 4.5, 13.8, 5.5, 12, 5.5)
          ..cubicTo(10.2, 5.5, 8.5, 4.5, 8, 3)
          ..close();
      case SplashGlyph.hanger:
        return Path()
          ..moveTo(12, 9.5)
          ..lineTo(3, 16)
          ..quadraticBezierTo(2, 17.8, 4, 17.8)
          ..lineTo(20, 17.8)
          ..quadraticBezierTo(22, 17.8, 21, 16)
          ..lineTo(12, 9.5)
          ..lineTo(12, 8.2)
          ..cubicTo(14.2, 8, 14.2, 5, 12, 5)
          ..cubicTo(10.4, 5, 10, 6.4, 10.3, 7.2);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    canvas.drawPath(
      _path(),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(GlyphPainter old) =>
      old.glyph != glyph || old.color != color;
}

/// Silhouette qui flotte lentement. [time] boucle de 0 à 1.
class FloatingGlyph extends StatelessWidget {
  const FloatingGlyph({
    super.key,
    required this.glyph,
    required this.time,
    required this.color,
    this.size = 56,
    this.angle = 0,
    this.phase = 0,
    this.animate = true,
  });

  final SplashGlyph glyph;
  final Animation<double> time;
  final Color color;
  final double size;
  final double angle;
  final double phase;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: time,
      builder: (context, _) {
        final dy = animate
            ? math.sin(2 * math.pi * (time.value + phase)) * 8
            : 0.0;
        return Transform.translate(
          offset: Offset(0, dy),
          child: Transform.rotate(
            angle: angle,
            child: CustomPaint(
              size: Size.square(size),
              painter: GlyphPainter(glyph, color),
            ),
          ),
        );
      },
    );
  }
}
