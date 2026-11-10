import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Trois couches de vagues qui finissent la bannière à la couleur de la page.
class ProfileBannerWave extends StatelessWidget {
  const ProfileBannerWave({super.key, required this.wave});
  final Animation<double> wave;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: wave,
        builder: (_, _) => CustomPaint(painter: _BannerWavePainter(wave.value)),
      ),
    );
  }
}

class _BannerWavePainter extends CustomPainter {
  const _BannerWavePainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final phase = t * 2 * math.pi;

    void layer(
      Color color,
      double alpha,
      double base,
      double amp,
      double shift,
    ) {
      final path = Path()..moveTo(0, h);
      for (var x = 0.0; x <= w; x += 6) {
        final y =
            h - base + math.sin(x / w * 3 * math.pi + phase + shift) * amp;
        path.lineTo(x, y);
      }
      path
        ..lineTo(w, h)
        ..close();
      canvas.drawPath(path, Paint()..color = color.withValues(alpha: alpha));
    }

    layer(PsBrand.waveLight, 0.35, 48, 8, 1.2);
    layer(PsBrand.waveDeep, 0.75, 34, 10, 0);
    layer(PsBrand.welcomeBackgroundMid, 1, 18, 7, 2.4);
  }

  @override
  bool shouldRepaint(_BannerWavePainter old) => old.t != t;
}
