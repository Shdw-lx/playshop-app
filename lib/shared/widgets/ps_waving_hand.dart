import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Main PlayShop qui salue (dessin `assets/brand/wave_hand.svg`).
/// Oscille trois fois puis marque une pause (boucle). Immobile si
/// « réduire les animations ».
class PsWavingHand extends StatefulWidget {
  const PsWavingHand({
    super.key,
    this.size = 30,
    this.asset = 'assets/brand/wave_hand.svg',
  });

  final double size;
  final String asset;

  @override
  State<PsWavingHand> createState() => _PsWavingHandState();
}

class _PsWavingHandState extends State<PsWavingHand>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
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
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, child) {
          // 0 → 0,55 : trois allers-retours qui s'amortissent ; puis pause.
          final u = (_c.value / 0.55).clamp(0.0, 1.0);
          final angle = _c.value < 0.55
              ? math.sin(u * 6 * math.pi) * 0.38 * (1 - u * 0.5)
              : 0.0;
          return Transform.rotate(
            angle: angle,
            alignment: const Alignment(0.0, 0.85), // pivot : le poignet
            child: child,
          );
        },
        child: SvgPicture.asset(
          widget.asset,
          width: widget.size,
          height: widget.size,
        ),
      ),
    );
  }
}
