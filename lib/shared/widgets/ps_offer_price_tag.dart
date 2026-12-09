import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Étiquette de prix : pastille pointue à gauche, avec son trou.
class PsPriceTag extends StatelessWidget {
  const PsPriceTag(this.label, {super.key, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    final c = color ?? p.warm;

    return CustomPaint(
      painter: _TagPainter(color: c, hole: p.background),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 10, 0),
        child: SizedBox(
          height: 24,
          child: Align(
            widthFactor: 1,
            child: Text(
              label,
              maxLines: 1,
              style: PsText.caption.copyWith(
                color: c,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TagPainter extends CustomPainter {
  const _TagPainter({required this.color, required this.hole});

  final Color color;
  final Color hole;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(9, 0)
      ..lineTo(w - h / 2, 0)
      ..arcToPoint(Offset(w - h / 2, h), radius: Radius.circular(h / 2))
      ..lineTo(9, h)
      ..lineTo(0, h / 2)
      ..close();

    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.16));
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color.withValues(alpha: 0.5),
    );
    canvas.drawCircle(Offset(6, h / 2), 2, Paint()..color = hole);
  }

  @override
  bool shouldRepaint(_TagPainter old) => old.color != color || old.hole != hole;
}
