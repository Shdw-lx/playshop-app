import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

enum OnboardingAccent { gradient, amber, blue }

/// Content model for one onboarding slide.
class OnboardingSlide {
  const OnboardingSlide({
    required this.image,
    required this.line1,
    this.prefix = '',
    required this.accent,
    required this.accentKind,
    this.accentScale = 1,
    required this.body,
  });

  final String image;
  final String line1;
  final String prefix;
  final String accent;
  final OnboardingAccent accentKind;
  final double accentScale;
  final String body;

  Color get dotColor => switch (accentKind) {
    OnboardingAccent.gradient => PsBrand.violet,
    OnboardingAccent.amber => PsBrand.amber,
    OnboardingAccent.blue => PsBrand.blue,
  };
}

/// Translucent action pill used by onboarding navigation.
class OnboardingTopPill extends StatelessWidget {
  const OnboardingTopPill({
    super.key,
    required this.visible,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final bool visible;
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AnimatedOpacity(
    opacity: visible ? 1 : 0,
    duration: PsDurations.panel,
    child: IgnorePointer(
      ignoring: !visible,
      child: ExcludeSemantics(
        excluding: !visible,
        child: Semantics(
          button: true,
          label: label,
          child: Material(
            color: PsBrand.glassFill,
            shape: const StadiumBorder(
              side: BorderSide(color: PsBrand.glassBorder),
            ),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: onPressed,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ExcludeSemantics(
                        child: Text(
                          label,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(icon, size: 18, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Animated, tappable page indicator for onboarding.
class OnboardingDropIndicator extends StatelessWidget {
  const OnboardingDropIndicator({
    super.key,
    required this.page,
    required this.count,
    required this.colors,
    required this.onSelect,
    required this.labelOf,
  });

  final double page;
  final int count;
  final List<Color> colors;
  final ValueChanged<int> onSelect;
  final String Function(int) labelOf;

  static const step = 28.0;
  static const height = 44.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: step * count,
    height: height,
    child: Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _DropPainter(page: page, count: count, colors: colors),
          ),
        ),
        Row(
          children: [
            for (var i = 0; i < count; i++)
              Semantics(
                button: true,
                selected: page.round() == i,
                label: labelOf(i),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onSelect(i),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: const SizedBox(width: step, height: height),
                  ),
                ),
              ),
          ],
        ),
      ],
    ),
  );
}

class _DropPainter extends CustomPainter {
  const _DropPainter({
    required this.page,
    required this.count,
    required this.colors,
  });

  final double page;
  final int count;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    const step = OnboardingDropIndicator.step;
    const diameter = 10.0;
    final centerY = size.height / 2;
    double centerX(int index) => step * index + step / 2;

    final off = Paint()..color = PsBrand.dotOff;
    for (var i = 0; i < count; i++) {
      canvas.drawCircle(Offset(centerX(i), centerY), diameter / 2, off);
    }

    final position = page.clamp(0.0, count - 1.0);
    final start = position.floor().clamp(0, count - 1);
    final end = math.min(start + 1, count - 1);
    final progress = position - start;
    final left =
        centerX(start) -
        diameter / 2 +
        (centerX(end) - centerX(start)) *
            Curves.easeInCubic.transform(progress);
    final right =
        centerX(start) +
        diameter / 2 +
        (centerX(end) - centerX(start)) *
            Curves.easeOutCubic.transform(progress);
    final height = diameter * (1 - 0.28 * math.sin(progress * math.pi)) + 2;
    final rect = RRect.fromLTRBR(
      left - 1,
      centerY - height / 2,
      right + 1,
      centerY + height / 2,
      Radius.circular(height / 2),
    );
    final color = Color.lerp(colors[start], colors[end], progress)!;

    canvas.drawRRect(
      rect,
      Paint()
        ..color = color.withValues(alpha: .55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawRRect(rect, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_DropPainter old) =>
      old.page != page || old.count != count || old.colors != colors;
}

/// Slide content with parallax art and animated title/body.
class OnboardingSlideView extends StatelessWidget {
  const OnboardingSlideView(
    this.slide, {
    super.key,
    required this.delta,
    required this.time,
  });

  final OnboardingSlide slide;
  final double delta;
  final double time;

  static const _textBlock = 190.0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final fade = (1 - delta.abs() * 0.9).clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        final artHeight = (constraints.maxHeight - _textBlock)
            .clamp(160.0, double.infinity)
            .toDouble();
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              SizedBox(
                height: artHeight,
                width: double.infinity,
                child: Transform.translate(
                  offset: Offset(-delta * width * 0.12, 0),
                  child: Opacity(
                    opacity: fade,
                    child: _OnboardingArt(slide, time: time),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Transform.translate(
                offset: Offset(-delta * width * 0.05, 0),
                child: Opacity(
                  opacity: fade,
                  child: Column(
                    children: [
                      _SlideTitle(slide),
                      const SizedBox(height: 12),
                      Text(
                        slide.body,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          color: PsBrand.bodyText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: PsSpacing.sm),
            ],
          ),
        );
      },
    );
  }
}

class _OnboardingArt extends StatelessWidget {
  const _OnboardingArt(this.slide, {required this.time});
  final OnboardingSlide slide;
  final double time;

  @override
  Widget build(BuildContext context) {
    final glow = 0.55 + 0.15 * math.sin(time * 2 * math.pi);
    final color = slide.dotColor;
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 0.5,
                    colors: [
                      color.withValues(alpha: glow),
                      color.withValues(alpha: glow * 0.45),
                      color.withValues(alpha: glow * 0.12),
                      color.withValues(alpha: 0),
                    ],
                    stops: const [0, 0.35, 0.7, 1],
                  ),
                ),
              ),
            ),
          ),
        ),
        Image.asset(
          slide.image,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) =>
              const PsMediaFrame(gradient: PsBrand.fallbackMedia),
        ),
      ],
    );
  }
}

/// Background boutique glyphs that gently float and shimmer.
class OnboardingSparklePainter extends CustomPainter {
  const OnboardingSparklePainter({required this.time, required this.color});
  final double time;
  final Color color;

  static const _spots = <(double, double, double, int, double, int, double)>[
    (0.10, 0.16, 0.00, 1, 20, 0, -0.25),
    (0.88, 0.12, 0.31, 1, 18, 1, 0.20),
    (0.18, 0.44, 0.62, 2, 9, 3, 0.0),
    (0.92, 0.40, 0.15, 1, 20, 2, 0.15),
    (0.07, 0.68, 0.77, 1, 18, 1, -0.2),
    (0.84, 0.64, 0.48, 2, 10, 3, 0.0),
    (0.52, 0.07, 0.90, 2, 8, 3, 0.0),
    (0.28, 0.84, 0.25, 1, 20, 0, 0.2),
    (0.74, 0.86, 0.55, 1, 20, 2, -0.15),
  ];

  static Path _shape(int kind) {
    final path = Path();
    switch (kind) {
      case 0:
        path.addRRect(
          RRect.fromLTRBR(.14, .36, .86, .94, const Radius.circular(.08)),
        );
        path.moveTo(.32, .36);
        path.cubicTo(.32, .04, .68, .04, .68, .36);
      case 1:
        path.moveTo(.35, .1);
        path.lineTo(.08, .28);
        path.lineTo(.22, .46);
        path.lineTo(.3, .40);
        path.lineTo(.3, .9);
        path.lineTo(.7, .9);
        path.lineTo(.7, .40);
        path.lineTo(.78, .46);
        path.lineTo(.92, .28);
        path.lineTo(.65, .1);
        path.quadraticBezierTo(.5, .28, .35, .1);
      case 2:
        path.moveTo(.5, .50);
        path.lineTo(.5, .38);
        path.cubicTo(.5, .18, .68, .18, .66, .32);
        path.moveTo(.5, .50);
        path.lineTo(.06, .82);
        path.lineTo(.94, .82);
        path.close();
      default:
        path.moveTo(.5, 0);
        path.quadraticBezierTo(.5, .5, 1, .5);
        path.quadraticBezierTo(.5, .5, .5, 1);
        path.quadraticBezierTo(.5, .5, 0, .5);
        path.quadraticBezierTo(.5, .5, .5, 0);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final spot in _spots) {
      final phase = (time * spot.$4 + spot.$3) * 2 * math.pi;
      final intensity = 0.5 + 0.5 * math.sin(phase);
      final drift = math.sin(phase) * 5;
      final px = spot.$5;
      final center = Offset(
        size.width * spot.$1,
        size.height * spot.$2 + drift,
      );
      final filled = spot.$6 == 3;
      final alpha = 0.10 + 0.22 * intensity;

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(spot.$7);
      canvas.scale(px, px);
      canvas.translate(-.5, -.5);
      final path = _shape(spot.$6);
      if (filled) {
        canvas.drawPath(
          path,
          Paint()..color = Colors.white.withValues(alpha: .25 + .6 * intensity),
        );
      } else {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5 / px
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round
            ..color = Color.lerp(
              Colors.white,
              color,
              .45,
            )!.withValues(alpha: alpha + .1),
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(OnboardingSparklePainter old) =>
      old.time != time || old.color != color;
}

class _SlideTitle extends StatelessWidget {
  const _SlideTitle(this.slide);
  final OnboardingSlide slide;

  static const _size = 22.0;

  @override
  Widget build(BuildContext context) {
    const base = TextStyle(
      fontSize: _size,
      fontWeight: FontWeight.w700,
      height: 1.3,
      color: Colors.white,
    );
    final accentSize = _size * slide.accentScale;
    final InlineSpan accentSpan = slide.accentKind == OnboardingAccent.gradient
        ? WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (rect) => PsBrand.vivid.createShader(rect),
              child: Text(
                slide.accent,
                style: base.copyWith(
                  fontSize: accentSize,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          )
        : TextSpan(
            text: slide.accent,
            style: TextStyle(color: slide.dotColor),
          );

    return Semantics(
      header: true,
      child: Text.rich(
        TextSpan(
          style: base,
          children: [
            TextSpan(text: '${slide.line1}\n'),
            if (slide.prefix.isNotEmpty) TextSpan(text: '${slide.prefix} '),
            accentSpan,
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
