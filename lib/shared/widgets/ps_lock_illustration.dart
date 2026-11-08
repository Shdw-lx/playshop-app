import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Cadenas 3D dessiné en code (pas d'image à charger) : halo, anse, corps
/// dégradé, trou de serrure et petits traits dorés. Flotte très légèrement.
class PsLockIllustration extends StatefulWidget {
  const PsLockIllustration({super.key, this.size = 150});
  final double size;

  @override
  State<PsLockIllustration> createState() => _PsLockIllustrationState();
}

class _PsLockIllustrationState extends State<PsLockIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) => CustomPaint(painter: _LockPainter(_c.value)),
        ),
      ),
    );
  }
}

class _LockPainter extends CustomPainter {
  const _LockPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final a = t * 2 * math.pi;
    final bob = math.sin(a) * s * 0.012;

    // Halo.
    canvas.drawCircle(
      Offset(s * .5, s * .52),
      s * .48,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                PsBrand.violet.withValues(alpha: .40 + .08 * math.sin(a)),
                PsBrand.violet.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(center: Offset(s * .5, s * .52), radius: s * .48),
            ),
    );

    canvas.save();
    canvas.translate(0, bob);

    // Anse.
    final shackle = Path()
      ..moveTo(s * .31, s * .50)
      ..lineTo(s * .31, s * .36)
      ..arcTo(
        Rect.fromCenter(
          center: Offset(s * .5, s * .36),
          width: s * .38,
          height: s * .38,
        ),
        math.pi,
        math.pi,
        false,
      )
      ..lineTo(s * .69, s * .50);
    canvas.drawPath(
      shackle,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * .115
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFC9B8FF), Color(0xFF6A5BF0)],
        ).createShader(Rect.fromLTWH(0, 0, s, s)),
    );

    // Corps.
    final body = RRect.fromRectAndRadius(
      Rect.fromLTRB(s * .20, s * .46, s * .80, s * .88),
      Radius.circular(s * .12),
    );
    canvas.drawRRect(
      body.shift(Offset(0, s * .025)),
      Paint()
        ..color = const Color(0xFF1B0F5C).withValues(alpha: .55)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * .04),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8E74FF), Color(0xFF4A3FD8), Color(0xFF3A2FB4)],
        ).createShader(body.outerRect),
    );
    // Reflet (liseré clair en haut à gauche).
    canvas.drawRRect(
      body.deflate(s * .012),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * .012
        ..color = Colors.white.withValues(alpha: .30),
    );

    // Trou de serrure.
    final key = Paint()..color = const Color(0xFF1A1050);
    canvas.drawCircle(Offset(s * .5, s * .62), s * .062, key);
    canvas.drawPath(
      Path()
        ..moveTo(s * .475, s * .64)
        ..lineTo(s * .525, s * .64)
        ..lineTo(s * .54, s * .76)
        ..lineTo(s * .46, s * .76)
        ..close(),
      key,
    );
    canvas.restore();

    // Petits traits dorés.
    final dash = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = s * .028
      ..color = PsBrand.amber.withValues(alpha: .75 + .25 * math.sin(a));
    void tick(double x, double y, double angle, double len) {
      canvas.save();
      canvas.translate(s * x, s * y);
      canvas.rotate(angle);
      canvas.drawLine(Offset.zero, Offset(s * len, 0), dash);
      canvas.restore();
    }

    tick(.80, .20, -.9, .09);
    tick(.86, .30, -.25, .10);
    tick(.84, .42, .35, .08);
  }

  @override
  bool shouldRepaint(_LockPainter old) => old.t != t;
}
