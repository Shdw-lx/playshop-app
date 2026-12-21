import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Barre de découpe : toute la vidéo, la partie gardée entourée de blanc, les
/// parties coupées assombries, et deux poignées à chevrons. Valeurs en secondes.
class StudioTrimBar extends StatelessWidget {
  const StudioTrimBar({
    super.key,
    required this.total,
    required this.start,
    required this.end,
    required this.min,
    required this.max,
    required this.maxLength,
    required this.others,
    required this.onChanged,
  });

  final double total;
  final double start;
  final double end;
  final double min;
  final double max;
  final double maxLength;
  final List<(double, double)> others;
  final void Function(double start, double end) onChanged;

  static const _handle = 16.0;
  static const _minLength = .5;
  static const _height = 60.0;

  double _bound(double v, double lo, double hi) =>
      hi < lo ? lo : v.clamp(lo, hi).toDouble();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        // Zone utile : entre les deux poignées au repos.
        final usable = math.max(1.0, box.maxWidth - 2 * _handle);
        final px = total <= 0 ? 1.0 : usable / total;
        double x(double s) => _handle + s * px;

        void moveStart(double dx) => onChanged(
          _bound(
            start + dx / px,
            math.max(min, end - maxLength),
            end - _minLength,
          ),
          end,
        );

        void moveEnd(double dx) => onChanged(
          start,
          _bound(
            end + dx / px,
            start + _minLength,
            math.min(max, start + maxLength),
          ),
        );

        return SizedBox(
          height: _height,
          width: box.maxWidth,
          child: Stack(
            children: [
              Positioned(
                left: _handle,
                right: _handle,
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0x29FFFFFF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              // Partie gardée.
              Positioned(
                left: x(start),
                width: (end - start) * px,
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [PsColors.accent, PsColors.accentBlue],
                    ),
                    border: const Border.symmetric(
                      horizontal: BorderSide(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ),
              // Parties coupées, assombries.
              Positioned(
                left: _handle,
                width: start * px,
                top: 0,
                bottom: 0,
                child: const ColoredBox(color: Color(0x80000000)),
              ),
              Positioned(
                left: x(end),
                right: _handle,
                top: 0,
                bottom: 0,
                child: const ColoredBox(color: PsColors.black80),
              ),
              _Handle(
                left: x(start) - _handle,
                icon: Icons.chevron_left_rounded,
                leading: true,
                onDrag: moveStart,
              ),
              _Handle(
                left: x(end),
                icon: Icons.chevron_right_rounded,
                leading: false,
                onDrag: moveEnd,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle({
    required this.left,
    required this.icon,
    required this.leading,
    required this.onDrag,
  });

  final double left;
  final IconData icon;
  final bool leading;
  final ValueChanged<double> onDrag;

  @override
  Widget build(BuildContext context) {
    const radius = Radius.circular(12);
    return Positioned(
      left: left,
      top: 0,
      bottom: 0,
      width: StudioTrimBar._handle,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (d) => onDrag(d.delta.dx),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: leading
                ? const BorderRadius.horizontal(left: radius)
                : const BorderRadius.horizontal(right: radius),
          ),
          child: Icon(icon, size: 16, color: Colors.black87),
        ),
      ),
    );
  }
}
