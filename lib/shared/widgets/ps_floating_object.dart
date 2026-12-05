import 'package:flutter/material.dart';
import 'package:playshop_app/core/a11y/a11y.dart';

/// Objet décoratif (image PNG/WebP transparente) qui flotte doucement.
/// Immobile si « réduire les animations ». [phase] (0 à 1) décale
/// l'animation pour que plusieurs objets ne bougent pas ensemble.
class PsFloatingObject extends StatefulWidget {
  const PsFloatingObject({
    super.key,
    required this.asset,
    this.size = 90,
    this.amplitude = 8,
    this.tilt = 0.06,
    this.phase = 0,
    this.period = const Duration(seconds: 5),
  });

  final String asset;
  final double size;
  final double amplitude;
  final double tilt;
  final double phase;
  final Duration period;

  @override
  State<PsFloatingObject> createState() => _PsFloatingObjectState();
}

class _PsFloatingObjectState extends State<PsFloatingObject>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.period,
    value: widget.phase,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (A11y.reduceMotion(context)) {
      _c
        ..stop()
        ..value = 0.5;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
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
      child: IgnorePointer(
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: _c,
            builder: (_, child) {
              final v = (Curves.easeInOut.transform(_c.value) - .5) * 2;
              return Transform.translate(
                offset: Offset(0, v * widget.amplitude),
                child: Transform.rotate(angle: v * widget.tilt, child: child),
              );
            },
            child: Image.asset(
              widget.asset,
              width: widget.size,
              filterQuality: FilterQuality.medium,
              errorBuilder: (_, _, _) =>
                  SizedBox.square(dimension: widget.size),
            ),
          ),
        ),
      ),
    );
  }
}
