import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Illustration décorative de la bannière visiteur (deux sacs + étincelles).
class FeedBagIllustration extends StatelessWidget {
  const FeedBagIllustration({super.key, this.size = 110});
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: const CustomPaint(painter: _BagPainter()),
      ),
    );
  }
}

class _BagPainter extends CustomPainter {
  const _BagPainter();

  void _sparkle(Canvas canvas, Offset c, double r, Color color) {
    final p = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
  }

  void _bag(Canvas canvas, Rect body, Gradient gradient, Color handle) {
    final cx = body.center.dx;
    final handlePath = Path()
      ..moveTo(cx - body.width * .2, body.top + 2)
      ..cubicTo(
        cx - body.width * .2,
        body.top - 16,
        cx + body.width * .2,
        body.top - 16,
        cx + body.width * .2,
        body.top + 2,
      );
    canvas.drawPath(
      handlePath,
      Paint()
        ..color = handle
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );
    final rrect = RRect.fromRectAndRadius(body, const Radius.circular(7));
    canvas.drawRRect(rrect, Paint()..shader = gradient.createShader(body));
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);

    const halo = Offset(50, 56);
    canvas.drawCircle(
      halo,
      46,
      Paint()
        ..shader = RadialGradient(
          colors: [
            PsBrand.violet.withValues(alpha: .35),
            PsBrand.violet.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: halo, radius: 46)),
    );

    // Sac du fond (orange) puis sac de devant (violet).
    _bag(
      canvas,
      const Rect.fromLTWH(48, 38, 38, 46),
      const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFFFC15A), Color(0xFFE97837)],
      ),
      const Color(0xFFFFC15A),
    );
    _bag(
      canvas,
      const Rect.fromLTWH(18, 46, 44, 46),
      PsBrand.vivid,
      PsBrand.diamondSoft,
    );

    _sparkle(canvas, const Offset(82, 20), 8, PsBrand.amber);
    _sparkle(canvas, const Offset(14, 30), 4.5, PsBrand.diamondSoft);
  }

  @override
  bool shouldRepaint(_BagPainter old) => false;
}
