import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_shop_sparkles.dart';

/// Fond des écrans d'authentification : dégradé sombre, vagues violettes en
/// bas et sacs / vêtements / cintres qui flottent (comme à l'accueil).
/// Boucle sans saut. Immobile si « réduire les animations ».
class PsAuthBackground extends StatefulWidget {
  const PsAuthBackground({
    super.key,
    required this.child,
    this.wave = true,
    this.sparkles = true,
  });

  final Widget child;
  final bool wave;
  final bool sparkles;

  @override
  State<PsAuthBackground> createState() => _PsAuthBackgroundState();
}

class _PsAuthBackgroundState extends State<PsAuthBackground>
    with SingleTickerProviderStateMixin {
  // Même durée de boucle que l'écran de bienvenue.
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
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
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: PsBrand.welcomeBackground),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (_, _) => CustomPaint(
                    painter: _WavePainter(t: _c.value, wave: widget.wave),
                    foregroundPainter: widget.sparkles
                        ? PsShopSparklePainter(
                            t: _c.value,
                            color: PsBrand.diamondSoft,
                          )
                        : null,
                  ),
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  const _WavePainter({required this.t, required this.wave});
  final double t;
  final bool wave;

  @override
  void paint(Canvas canvas, Size size) {
    if (!wave) return;
    final h = size.height;
    final phase = t * 2 * math.pi;
    final top = (h * 0.20).clamp(110.0, 220.0);

    void layer(Color c, double alpha, double amp, double shift, double k) {
      final path = Path()..moveTo(0, h);
      for (var x = 0.0; x <= size.width; x += 8) {
        final y =
            h -
            top * k +
            math.sin(x / size.width * 2 * math.pi + phase + shift) * amp;
        path.lineTo(x, y);
      }
      path
        ..lineTo(size.width, h)
        ..close();
      canvas.drawPath(path, Paint()..color = c.withValues(alpha: alpha));
    }

    layer(PsBrand.waveLight, 0.30, 10, 1.2, 0.80);
    layer(PsBrand.waveDeep, 0.65, 14, 0, 0.55);
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.t != t || old.wave != wave;
}
