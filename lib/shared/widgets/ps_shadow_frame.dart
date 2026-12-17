import 'package:flutter/material.dart';

/// Dessine les ombres seulement à l'extérieur de la forme, comme `box-shadow`
/// en CSS. Un BoxShadow Flutter passe aussi sous une carte translucide et la
/// fonce ; ici l'intérieur reste intact et laisse voir ce qui est derrière.
class PsShadowFrame extends StatelessWidget {
  const PsShadowFrame({
    super.key,
    required this.radius,
    required this.shadows,
    required this.child,
  });

  final double radius;
  final List<BoxShadow> shadows;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _OutsideShadowPainter(radius, shadows),
    child: child,
  );
}

class _OutsideShadowPainter extends CustomPainter {
  _OutsideShadowPainter(this.radius, this.shadows);

  final double radius;
  final List<BoxShadow> shadows;

  @override
  void paint(Canvas canvas, Size size) {
    final box = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(box, Radius.circular(radius));
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(box.inflate(400))
      ..addRRect(rrect);
    canvas.save();
    canvas.clipPath(outside);
    for (final s in shadows) {
      canvas.drawRRect(
        rrect.shift(s.offset).inflate(s.spreadRadius),
        s.toPaint(),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OutsideShadowPainter old) =>
      old.radius != radius || old.shadows != shadows;
}
