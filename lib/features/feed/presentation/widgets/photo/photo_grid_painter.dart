import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Règle des tiers et angles blancs de la maquette (dessinés hors de la
/// capture : ils ne finissent pas dans la photo).
class PhotoGridPainter extends CustomPainter {
  const PhotoGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final thin = Paint()
      ..color = PsColors.white25
      ..strokeWidth = 1;
    for (var i = 1; i < 3; i++) {
      final x = size.width * i / 3;
      final y = size.height * i / 3;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), thin);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), thin);
    }
    final p = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    const a = 28.0;
    const m = 10.0;
    final w = size.width;
    final h = size.height;
    // x, y, sens horizontal, sens vertical (vers l'intérieur du cadre).
    for (final c in [
      (m, m, 1.0, 1.0),
      (w - m, m, -1.0, 1.0),
      (m, h - m, 1.0, -1.0),
      (w - m, h - m, -1.0, -1.0),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(c.$1, c.$2 + c.$4 * a)
          ..lineTo(c.$1, c.$2)
          ..lineTo(c.$1 + c.$3 * a, c.$2),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(PhotoGridPainter old) => false;
}
