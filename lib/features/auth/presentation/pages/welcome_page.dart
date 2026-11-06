import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/a11y/a11y.dart';
import 'package:playshop_app/features/auth/data/onboarding_store.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';
import 'package:playshop_app/features/auth/presentation/widgets/auth_widgets.dart';

// Les couleurs viennent de PsBrand (lib/app/theme/tokens.dart).

enum _Accent { gradient, amber, blue }

class _Slide {
  const _Slide({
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
  final String prefix; // texte neutre avant le mot coloré (2e ligne)
  final String accent; // mot coloré
  final _Accent accentKind;
  final double accentScale;
  final String body;

  Color get dotColor => switch (accentKind) {
    _Accent.gradient => PsBrand.violet,
    _Accent.amber => PsBrand.amber,
    _Accent.blue => PsBrand.blue,
  };
}

class WelcomePage extends ConsumerStatefulWidget {
  const WelcomePage({super.key});

  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage>
    with SingleTickerProviderStateMixin {
  static const _count = 4;
  final _controller = PageController();
  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  );
  int _page = 0;

  bool get _isLast => _page == _count - 1;

  /// Position continue (ex. 1.4 pendant un glissement).
  double get _currentPage =>
      _controller.hasClients && _controller.position.haveDimensions
      ? (_controller.page ?? _page.toDouble())
      : _page.toDouble();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Mouvement continu coupé si l'utilisateur a réduit les animations.
    if (MediaQuery.disableAnimationsOf(context)) {
      _ambient.stop();
    } else if (!_ambient.isAnimating) {
      _ambient.repeat();
    }
  }

  @override
  void dispose() {
    _ambient.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish(String route, {bool push = false}) async {
    await ref.read(onboardingStoreProvider).markSeen();
    if (!mounted) return;
    if (push) {
      context.push(route);
    } else {
      context.go(route);
    }
  }

  void _goTo(int index) {
    final target = index.clamp(0, _count - 1);
    final current = _controller.hasClients
        ? (_controller.page ?? _page.toDouble()).round()
        : _page;
    if (target == current) return;
    // Plus la distance est grande, plus l'animation est longue (reste fluide).
    final ms = 650 + 150 * ((target - current).abs() - 1);
    _controller.animateToPage(
      target,
      duration: A11y.motion(context, Duration(milliseconds: ms)),
      curve: Curves.easeInOutCubicEmphasized,
    );
  }

  void _go(int delta) => _goTo(_page + delta);

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    if (e.logicalKey == LogicalKeyboardKey.arrowRight ||
        e.logicalKey == LogicalKeyboardKey.pageDown) {
      _go(1);
      return KeyEventResult.handled;
    }
    if (e.logicalKey == LogicalKeyboardKey.arrowLeft ||
        e.logicalKey == LogicalKeyboardKey.pageUp) {
      _go(-1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _next() {
    if (_isLast) {
      _finish(AppRoutes.feed);
      return;
    }
    _go(1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final slides = [
      _Slide(
        image: 'assets/onboarding/welcome_1.webp',
        line1: l10n.onboarding1Line1,
        accent: l10n.appName,
        accentKind: _Accent.gradient,
        accentScale: 1.8,
        body: l10n.onboarding1Body,
      ),
      _Slide(
        image: 'assets/onboarding/welcome_2.webp',
        line1: l10n.onboarding2Line1,
        prefix: l10n.onboarding2Prefix,
        accent: l10n.onboarding2Accent,
        accentKind: _Accent.amber,
        body: l10n.onboarding2Body,
      ),
      _Slide(
        image: 'assets/onboarding/welcome_3.webp',
        line1: l10n.onboarding3Line1,
        prefix: l10n.onboarding3Prefix,
        accent: l10n.onboarding3Accent,
        accentKind: _Accent.blue,
        body: l10n.onboarding3Body,
      ),
      _Slide(
        image: 'assets/onboarding/welcome_4.webp',
        line1: l10n.onboarding4Line1,
        prefix: l10n.onboarding4Prefix,
        accent: l10n.appName,
        accentKind: _Accent.gradient,
        accentScale: 1.3,
        body: l10n.onboarding4Body,
      ),
    ];

    final label = _page == 0
        ? l10n.actionExplore
        : (_isLast ? l10n.actionStart : l10n.actionNext);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: PsBrand.welcomeBackgroundMid,
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: PsBrand.welcomeBackground),
          child: Focus(
            autofocus: true,
            onKeyEvent: _onKey,
            child: Stack(
              children: [
                // Étincelles de fond, communes à toutes les pages.
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _ambient,
                      builder: (_, _) => CustomPaint(
                        painter: _SparklePainter(
                          t: _ambient.value,
                          color: slides[_page].dotColor,
                        ),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          PsSpacing.sm,
                          PsSpacing.xs,
                          PsSpacing.sm,
                          0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // « Passer » : consultation publique sans compte
                            // (cahier §1). Masqué sur la dernière page.
                            _TopPill(
                              visible: !_isLast,
                              icon: Icons.arrow_forward_rounded,
                              label: l10n.actionSkip,
                              onPressed: () => _finish(AppRoutes.feed),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: PageView.builder(
                          controller: _controller,
                          itemCount: _count,
                          onPageChanged: (i) => setState(() => _page = i),
                          itemBuilder: (_, i) => AnimatedBuilder(
                            animation: Listenable.merge([
                              _controller,
                              _ambient,
                            ]),
                            builder: (_, _) {
                              final p =
                                  _controller.hasClients &&
                                      _controller.position.haveDimensions
                                  ? _controller.page ?? _page.toDouble()
                                  : _page.toDouble();
                              return _WelcomeSlide(
                                slides[i],
                                delta: (p - i).clamp(-1.0, 1.0),
                                t: _ambient.value,
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: PsSpacing.md),
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (_, _) => _DropIndicator(
                          page: _currentPage,
                          count: _count,
                          colors: [for (final sl in slides) sl.dotColor],
                          onSelect: _goTo,
                          labelOf: (i) => '${i + 1} / $_count',
                        ),
                      ),
                      const SizedBox(height: PsSpacing.xl),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          24,
                          0,
                          24,
                          PsSpacing.md,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 320),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                PsGradientButton(
                                  label: label,
                                  onPressed: _next,
                                  expanded: true,
                                  gradient: PsBrand.vivid,
                                  pill: true,
                                  trailingIcon: Icons.arrow_forward_rounded,
                                ),
                                const SizedBox(height: 6),
                                // Place réservée : pas de saut de mise en page.
                                AnimatedOpacity(
                                  opacity: _isLast ? 1 : 0,
                                  duration: PsDurations.panel,
                                  child: IgnorePointer(
                                    ignoring: !_isLast,
                                    child: ExcludeSemantics(
                                      excluding: !_isLast,
                                      child: Wrap(
                                        alignment: WrapAlignment.center,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          AuthLink(
                                            label: l10n.actionCreateAccount,
                                            onPressed: () => _finish(
                                              AppRoutes.signUp,
                                              push: true,
                                            ),
                                          ),
                                          const Text(
                                            '·',
                                            style: TextStyle(
                                              color: PsBrand.fieldHint,
                                            ),
                                          ),
                                          AuthLink(
                                            label: l10n.authSignInLink,
                                            onPressed: () => _finish(
                                              AppRoutes.signIn,
                                              push: true,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bouton « pilule » translucide du haut (Précédent / Passer).
class _TopPill extends StatelessWidget {
  const _TopPill({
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
  Widget build(BuildContext context) {
    final iconW = Icon(icon, size: 18, color: Colors.white);
    return AnimatedOpacity(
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
              shape: StadiumBorder(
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
                        iconW,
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
}

/// Indicateur « goutte d'eau » : la pastille active s'étire vers la page
/// suivante puis se resserre, suivant le glissement en continu.
class _DropIndicator extends StatelessWidget {
  const _DropIndicator({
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
  Widget build(BuildContext context) {
    return SizedBox(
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
    const step = _DropIndicator.step;
    const d = 10.0; // diamètre d'une pastille
    final cy = size.height / 2;
    double cx(int i) => step * i + step / 2;

    final off = Paint()..color = PsBrand.dotOff;
    for (var i = 0; i < count; i++) {
      canvas.drawCircle(Offset(cx(i), cy), d / 2, off);
    }

    final p = page.clamp(0.0, count - 1.0);
    final i0 = p.floor().clamp(0, count - 1);
    final i1 = math.min(i0 + 1, count - 1);
    final f = p - i0;

    // Le bord avant part tôt, le bord arrière suit : effet de goutte.
    final left =
        cx(i0) - d / 2 + (cx(i1) - cx(i0)) * Curves.easeInCubic.transform(f);
    final right =
        cx(i0) + d / 2 + (cx(i1) - cx(i0)) * Curves.easeOutCubic.transform(f);
    final h = d * (1 - 0.28 * math.sin(f * math.pi)) + 2; // un peu plus grosse
    final rect = RRect.fromLTRBR(
      left - 1,
      cy - h / 2,
      right + 1,
      cy + h / 2,
      Radius.circular(h / 2),
    );
    final color = Color.lerp(colors[i0], colors[i1], f)!;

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

class _WelcomeSlide extends StatelessWidget {
  const _WelcomeSlide(this.slide, {required this.delta, required this.t});
  final _Slide slide;

  /// Position relative de la page : 0 = au centre, ±1 = sortie de l'écran.
  final double delta;

  /// Horloge d'ambiance 0..1 (boucle).
  final double t;

  // Hauteur approximative du bloc texte (titre + corps + espacements).
  static const _textBlock = 190.0;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final fade = (1 - delta.abs() * 0.9).clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (context, c) {
        final artHeight = (c.maxHeight - _textBlock)
            .clamp(160.0, double.infinity)
            .toDouble();

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              SizedBox(
                height: artHeight,
                width: double.infinity,
                // Parallaxe : l'image glisse plus vite que le texte.
                child: Transform.translate(
                  offset: Offset(-delta * w * 0.12, 0),
                  child: Opacity(
                    opacity: fade,
                    child: _WelcomeArt(slide, t: t),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Transform.translate(
                offset: Offset(-delta * w * 0.05, 0),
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

/// Illustration posée sur la page : halo coloré derrière, flottement léger.
/// Les WebP sont transparents : aucun masque n'est nécessaire.
class _WelcomeArt extends StatelessWidget {
  const _WelcomeArt(this.slide, {required this.t});
  final _Slide slide;
  final double t;

  @override
  Widget build(BuildContext context) {
    // Seul le halo respire (cycle entier => sans saut). Il est dessiné dans un
    // carré inscrit dans la zone et s'éteint AVANT d'en toucher les bords :
    // aucune limite visible.
    final a = t * 2 * math.pi;
    final glow = 0.55 + 0.15 * math.sin(a);
    final c = slide.dotColor;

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
                      c.withValues(alpha: glow),
                      c.withValues(alpha: glow * 0.45),
                      c.withValues(alpha: glow * 0.12),
                      c.withValues(alpha: 0),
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
          // Image introuvable : on garde le fond animé.
          errorBuilder: (_, _, _) =>
              const PsMediaFrame(gradient: PsBrand.fallbackMedia),
        ),
      ],
    );
  }
}

/// Petits objets de boutique (sac, t-shirt, cintre, étincelle) qui flottent
/// et scintillent doucement en fond. Cycles entiers => boucle sans saut.
class _SparklePainter extends CustomPainter {
  const _SparklePainter({required this.t, required this.color});
  final double t;
  final Color color;

  // (x, y en fraction, phase, cycles, taille px, forme, rotation rad)
  static const _spots = <(double, double, double, int, double, int, double)>[
    (0.10, 0.16, 0.00, 1, 20, 0, -0.25), // sac
    (0.88, 0.12, 0.31, 1, 18, 1, 0.20), // t-shirt
    (0.18, 0.44, 0.62, 2, 9, 3, 0.0), // étincelle
    (0.92, 0.40, 0.15, 1, 20, 2, 0.15), // cintre
    (0.07, 0.68, 0.77, 1, 18, 1, -0.2),
    (0.84, 0.64, 0.48, 2, 10, 3, 0.0),
    (0.52, 0.07, 0.90, 2, 8, 3, 0.0),
    (0.28, 0.84, 0.25, 1, 20, 0, 0.2),
    (0.74, 0.86, 0.55, 1, 20, 2, -0.15),
  ];

  static Path _shape(int kind) {
    final p = Path();
    switch (kind) {
      case 0: // sac
        p.addRRect(
          RRect.fromLTRBR(.14, .36, .86, .94, const Radius.circular(.08)),
        );
        p.moveTo(.32, .36);
        p.cubicTo(.32, .04, .68, .04, .68, .36);
      case 1: // t-shirt
        p.moveTo(.35, .1);
        p.lineTo(.08, .28);
        p.lineTo(.22, .46);
        p.lineTo(.3, .40);
        p.lineTo(.3, .9);
        p.lineTo(.7, .9);
        p.lineTo(.7, .40);
        p.lineTo(.78, .46);
        p.lineTo(.92, .28);
        p.lineTo(.65, .1);
        p.quadraticBezierTo(.5, .28, .35, .1);
      case 2: // cintre
        p.moveTo(.5, .50);
        p.lineTo(.5, .38);
        p.cubicTo(.5, .18, .68, .18, .66, .32);
        p.moveTo(.5, .50);
        p.lineTo(.06, .82);
        p.lineTo(.94, .82);
        p.close();
      default: // étincelle à 4 branches
        p.moveTo(.5, 0);
        p.quadraticBezierTo(.5, .5, 1, .5);
        p.quadraticBezierTo(.5, .5, .5, 1);
        p.quadraticBezierTo(.5, .5, 0, .5);
        p.quadraticBezierTo(.5, .5, .5, 0);
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in _spots) {
      final k = 0.5 + 0.5 * math.sin((t * s.$4 + s.$3) * 2 * math.pi);
      final drift = math.sin((t * s.$4 + s.$3) * 2 * math.pi) * 5;
      final px = s.$5;
      final c = Offset(size.width * s.$1, size.height * s.$2 + drift);
      final filled = s.$6 == 3;
      final alpha = 0.10 + 0.22 * k;

      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(s.$7);
      canvas.scale(px, px);
      canvas.translate(-.5, -.5);
      final path = _shape(s.$6);
      if (filled) {
        canvas.drawPath(
          path,
          Paint()..color = Colors.white.withValues(alpha: .25 + .6 * k),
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
  bool shouldRepaint(_SparklePainter old) => old.t != t || old.color != color;
}

class _SlideTitle extends StatelessWidget {
  const _SlideTitle(this.slide);
  final _Slide slide;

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

    final InlineSpan accentSpan = slide.accentKind == _Accent.gradient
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
