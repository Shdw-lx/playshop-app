import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Fond des maquettes glass : #0B0B0F + trois halos (violet, bleu, ambre).
/// À placer AUTOUR du Scaffold, qui doit être transparent :
/// PsBackground(child: Scaffold(backgroundColor: Colors.transparent, ...))
class PsBackground extends StatefulWidget {
  const PsBackground({super.key, required this.child, this.animate = true});

  final Widget child;
  final bool animate;

  @override
  State<PsBackground> createState() => _PsBackgroundState();
}

class _Halo {
  const _Halo(this.color, this.alpha, this.fx, this.fy, this.fs, this.phase);

  final Color color;
  final double alpha;
  final double fx; // position gauche / largeur de l'écran
  final double fy; // position haut / hauteur de l'écran
  final double fs; // taille / largeur de l'écran
  final double phase;
}

// Valeurs relevées dans la maquette (cadre de 390 x 844).
const _halos = [
  _Halo(PsGlass.haloViolet, 0.50, -120 / 390, 60 / 844, 380 / 390, 0.00),
  _Halo(PsGlass.haloBlue, 0.42, 150 / 390, 330 / 844, 380 / 390, 0.33),
  _Halo(PsGlass.haloAmber, 0.22, -80 / 390, 600 / 844, 340 / 390, 0.66),
];

/// Opacité qui « respire » entre 65 % et 100 %.
class _Breath extends Animatable<double> {
  const _Breath(this.phase);

  final double phase;

  @override
  double transform(double t) =>
      0.65 + 0.35 * (0.5 + 0.5 * math.sin(2 * math.pi * (t + phase)));
}

/// Léger déplacement (en fraction de la taille du halo, soit ~11 px).
class _Drift extends Animatable<Offset> {
  const _Drift(this.phase);

  final double phase;

  @override
  Offset transform(double t) {
    final a = 2 * math.pi * (t + phase);
    return Offset(0.03 * math.sin(a), 0.02 * math.cos(a));
  }
}

class _PsBackgroundState extends State<PsBackground>
    with SingleTickerProviderStateMixin {
  static const _period = Duration(seconds: 16);

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: _period,
  );
  bool _running = false;

  void _sync() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final run =
        widget.animate && dark && !MediaQuery.disableAnimationsOf(context);
    if (run == _running) return;
    _running = run;
    if (run) {
      // Phase commune à toutes les instances : pas de saut entre deux écrans.
      final ms = DateTime.now().millisecondsSinceEpoch % _period.inMilliseconds;
      _c.value = ms / _period.inMilliseconds;
      _c.repeat();
    } else {
      _c.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant PsBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _halo(_Halo halo, double w, double h) {
    final size = halo.fs * w;
    return Positioned(
      left: halo.fx * w,
      top: halo.fy * h,
      width: size,
      height: size,
      child: IgnorePointer(
        child: FadeTransition(
          opacity: _c.drive(_Breath(halo.phase)),
          child: SlideTransition(
            position: _c.drive(_Drift(halo.phase)),
            child: RepaintBoundary(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [
                      halo.color.withValues(alpha: halo.alpha),
                      halo.color.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (Theme.of(context).brightness == Brightness.light) {
      return ColoredBox(color: PsPalette.light.background, child: widget.child);
    }
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final h = box.hasBoundedHeight
            ? box.maxHeight
            : MediaQuery.sizeOf(context).height;
        return Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: PsPalette.dark.background),
            for (final halo in _halos) _halo(halo, w, h),
            widget.child,
          ],
        );
      },
    );
  }
}
