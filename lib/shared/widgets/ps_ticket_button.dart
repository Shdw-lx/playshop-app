import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';

const _violet = Color(0xFF7C3AED);
const _blue = Color(0xFF3B82F6);
const _priceColor = Color(0xFFFDE68A);

/// Bouton « ticket » des maquettes : pointe trouée à gauche, pilule à droite,
/// pointillé au milieu. À gauche l'action, à droite le prix.
class PsTicketButton extends StatefulWidget {
  const PsTicketButton({
    super.key,
    required this.label,
    required this.trailing,
    required this.onPressed,
  });

  final String label;
  final String trailing;
  final VoidCallback onPressed;

  @override
  State<PsTicketButton> createState() => _PsTicketButtonState();
}

class _PsTicketButtonState extends State<PsTicketButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    return Semantics(
      button: true,
      label: '${widget.label}, ${widget.trailing}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onPressed,
        onTapDown: (_) => setState(() => _down = true),
        onTapUp: (_) => setState(() => _down = false),
        onTapCancel: () => setState(() => _down = false),
        child: AnimatedOpacity(
          duration: PsDurations.icon,
          opacity: _down ? .85 : 1,
          child: CustomPaint(
            painter: _TicketPainter(p.background),
            child: SizedBox(
              height: 52,
              child: Row(
                children: [
                  const SizedBox(width: 27),
                  Expanded(
                    flex: 102,
                    child: Center(
                      child: Text(
                        widget.label,
                        maxLines: 1,
                        style: PsText.button.copyWith(color: p.textPrimary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    flex: 125,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.trailing,
                          maxLines: 1,
                          style: PsText.button.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: _priceColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TicketPainter extends CustomPainter {
  _TicketPainter(this.hole);

  final Color hole;

  @override
  void paint(Canvas canvas, Size s) {
    final r = s.height / 2;
    final notch = s.height * 21 / 52;
    final body = Path()
      ..moveTo(notch, 0)
      ..lineTo(s.width - r, 0)
      ..arcToPoint(Offset(s.width - r, s.height), radius: Radius.circular(r))
      ..lineTo(notch, s.height)
      ..lineTo(0, r)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_violet, _blue],
        ).createShader(Offset.zero & s),
    );
    canvas.drawCircle(Offset(13, r), 3.5, Paint()..color = hole);

    // Pointillé entre l'action et le prix (même partage que la ligne).
    final x = 27 + (s.width - 35) * 102 / 227 + 3;
    final dash = Paint()
      ..color = const Color(0x8CFFFFFF)
      ..strokeWidth = 1.5;
    for (var y = 9.0; y < s.height - 9; y += 6) {
      canvas.drawLine(Offset(x, y), Offset(x, y + 3), dash);
    }
  }

  @override
  bool shouldRepaint(_TicketPainter old) => old.hole != hole;
}
