import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Illustration décorative d'une boutique (store à rayures + badge « + »).
class ShopIllustration extends StatelessWidget {
  const ShopIllustration({super.key, this.size = 130});
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: size,
        height: size,
        child: const CustomPaint(painter: _ShopPainter()),
      ),
    );
  }
}

class _ShopPainter extends CustomPainter {
  const _ShopPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);

    // Halo.
    const halo = Offset(50, 54);
    canvas.drawCircle(
      halo,
      48,
      Paint()
        ..shader = RadialGradient(
          colors: [
            PsBrand.violet.withValues(alpha: .38),
            PsBrand.violet.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: halo, radius: 48)),
    );

    // Corps.
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(20, 42, 60, 42),
      const Radius.circular(5),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [PsBrand.waveLight, PsBrand.waveDeep],
        ).createShader(body.outerRect),
    );

    // Vitrine et porte.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(27, 58, 22, 15),
        const Radius.circular(3),
      ),
      Paint()..color = PsBrand.amber.withValues(alpha: .9),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(58, 56, 16, 28),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF140E2E),
    );

    // Auvent : 5 bandes à bord festonné + liseré du haut.
    for (var i = 0; i < 5; i++) {
      final x = 14 + i * 14.4;
      final stripe = Path()
        ..moveTo(x, 24)
        ..lineTo(x + 14.4, 24)
        ..lineTo(x + 14.4, 40)
        ..quadraticBezierTo(x + 7.2, 48, x, 40)
        ..close();
      canvas.drawPath(
        stripe,
        Paint()..color = i.isEven ? PsBrand.violet : PsBrand.amber,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(10, 18, 80, 9),
        const Radius.circular(4.5),
      ),
      Paint()..color = PsBrand.link,
    );

    // Badge « + ».
    const c = Offset(80, 80);
    canvas.drawCircle(c, 14, Paint()..color = PsBrand.welcomeBackgroundMid);
    canvas.drawCircle(
      c,
      12,
      Paint()
        ..shader = PsBrand.vivid.createShader(
          Rect.fromCircle(center: c, radius: 12),
        ),
    );
    final plus = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(80, 74), const Offset(80, 86), plus);
    canvas.drawLine(const Offset(74, 80), const Offset(86, 80), plus);
  }

  @override
  bool shouldRepaint(_ShopPainter old) => false;
}
