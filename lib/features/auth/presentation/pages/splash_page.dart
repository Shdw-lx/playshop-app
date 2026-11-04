import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/a11y/a11y.dart';
import 'package:playshop_app/core/config/app_config.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/auth/presentation/widgets/splash_glyphs.dart';
import 'package:playshop_app/shared/widgets/ps_lattice.dart';
import 'package:playshop_app/shared/widgets/fill_reveal_logo.dart';
import 'package:playshop_app/features/auth/data/onboarding_store.dart';

// ── Réglages visuels (relevés sur la maquette 01-splash ; à ajuster à l'œil) ──
// Durée visible par l'utilisateur ≈ main + end + hold + exit ≈ 3,2 s.
const _fillMainDuration = Duration(milliseconds: 2200); // 0 -> 85 %
const _fillEndDuration = Duration(
  milliseconds: 400,
); // 85 -> 100 % (session prête)
const _holdAfterFull = Duration(
  milliseconds: 300,
); // « P » plein avant de partir
const _exitDuration = Duration(milliseconds: 350); // fondu de sortie
const _ambientDuration = Duration(seconds: 12);
const _haloColor = Color(0xFF301B57);
const _glyphOpacity = 0.07;
const _latticeSpacing = 28.0;
const _latticeFadeStart = 0.66;
const _latticeFadeEnd = 0.92;
const _logoHeight = 72.0;

/// Mode développement : `--dart-define=HOLD_SPLASH=true` garde la splash
/// affichée (clic = rejouer, clic long = ouvrir l'app). Ignoré en production.
const _holdSplash = bool.fromEnvironment('HOLD_SPLASH');

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with TickerProviderStateMixin {
  late final AnimationController _fill = AnimationController(vsync: this);
  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: _ambientDuration,
  );
  late final AnimationController _exit = AnimationController(
    vsync: this,
    duration: _exitDuration,
  );

  bool _started = false;
  bool _reduceMotion = false;

  bool get _hold => _holdSplash && !ref.read(appConfigProvider).isProd;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reduceMotion = A11y.reduceMotion(context);
    if (!_reduceMotion) _ambient.repeat();
    _run();
  }

  Future<void> _run() async {
    await _playFill();
    if (!mounted || _hold) return;
    await Future<void>.delayed(_holdAfterFull);
    if (!mounted) return;
    if (!_reduceMotion) await _exit.forward();
    if (!mounted) return;
    context.go(_nextRoute());
  }

  /// Le « P » joue le rôle d'une barre de progression : il monte à 85 %, attend
  /// que la session soit restaurée, puis finit de se remplir.
  Future<void> _playFill() async {
    if (_reduceMotion) {
      _fill.value = 1;
      await Future<void>.delayed(const Duration(milliseconds: 800));
      return;
    }
    _fill.value = 0;
    await _fill.animateTo(
      0.85,
      duration: _fillMainDuration,
      curve: Curves.easeInOutCubic,
    );
    if (!mounted) return;
    await _sessionReady();
    if (!mounted) return;
    await _fill.animateTo(1, duration: _fillEndDuration, curve: Curves.easeOut);
  }

  Future<void> _sessionReady() async {
    if (ref.read(sessionControllerProvider) != SessionStatus.unknown) return;
    final done = Completer<void>();
    final sub = ref.listenManual(sessionControllerProvider, (_, next) {
      if (next != SessionStatus.unknown && !done.isCompleted) done.complete();
    });
    await done.future.timeout(const Duration(seconds: 5), onTimeout: () {});
    sub.close();
  }

  @override
  void dispose() {
    _fill.dispose();
    _ambient.dispose();
    _exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final page = _buildSplash(context);
    if (!_hold) return page;
    // Mode développement : clic = rejouer, clic long = ouvrir l'app.
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _playFill(),
      onLongPress: () => context.go(_nextRoute()),
      child: page,
    );
  }

  Widget _buildSplash(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;
    final glyphColor = p.textPrimary.withValues(alpha: _glyphOpacity);

    return Scaffold(
      backgroundColor: p.background,
      body: FadeTransition(
        opacity: Tween<double>(begin: 1, end: 0).animate(_exit),
        child: Semantics(
          label: '${l10n.appName}. ${l10n.splashTagline}',
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Halo violet (monte en intensité pendant le remplissage).
              AnimatedBuilder(
                animation: _fill,
                builder: (context, _) => Opacity(
                  opacity: 0.55 + 0.45 * _fill.value,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(0, -0.5),
                        radius: 0.55,
                        colors: [_haloColor, Color(0x00301B57)],
                      ),
                    ),
                  ),
                ),
              ),
              ExcludeSemantics(
                child: LayoutBuilder(
                  builder: (context, c) {
                    final w = c.maxWidth, h = c.maxHeight;
                    return Stack(
                      children: [
                        // Grillage : plein écran, fondu intégré au dessin.
                        Positioned.fill(
                          child: CustomPaint(
                            painter: LatticePainter(
                              time: _ambient,
                              spacing: _latticeSpacing,
                              fadeStart: _latticeFadeStart,
                              fadeEnd: _latticeFadeEnd,
                              lineColor: p.warm.withValues(alpha: 0.22),
                              glowColor: p.warm,
                              animate: !_reduceMotion,
                            ),
                          ),
                        ),
                        Positioned(
                          left: w * 0.08,
                          top: h * 0.12,
                          child: FloatingGlyph(
                            glyph: SplashGlyph.bag,
                            time: _ambient,
                            color: glyphColor,
                            size: 56,
                            angle: -0.2,
                            animate: !_reduceMotion,
                          ),
                        ),
                        Positioned(
                          right: w * 0.08,
                          top: h * 0.2,
                          child: FloatingGlyph(
                            glyph: SplashGlyph.tee,
                            time: _ambient,
                            color: glyphColor,
                            size: 64,
                            angle: 0.18,
                            phase: 0.33,
                            animate: !_reduceMotion,
                          ),
                        ),
                        Positioned(
                          left: w * 0.1,
                          top: h * 0.58,
                          child: FloatingGlyph(
                            glyph: SplashGlyph.hanger,
                            time: _ambient,
                            color: glyphColor,
                            size: 52,
                            angle: -0.1,
                            phase: 0.66,
                            animate: !_reduceMotion,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              Align(
                alignment: const Alignment(0, -0.1),
                child: AnimatedBuilder(
                  animation: _fill,
                  builder: (context, _) {
                    final textOpacity = (_fill.value / 0.4).clamp(0.0, 1.0);
                    // FittedBox : rétrécit au lieu de déborder (fenêtre minuscule).
                    return FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FillRevealLogo(
                            progress: _fill.value,
                            height: _logoHeight,
                          ),
                          const SizedBox(height: PsSpacing.xl),
                          Opacity(
                            opacity: textOpacity,
                            child: Text(
                              l10n.appName,
                              style: TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                                color: p.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: PsSpacing.sm),
                          Opacity(
                            opacity: textOpacity,
                            child: Text(
                              l10n.splashTagline,
                              style: TextStyle(
                                fontSize: 13,
                                color: p.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Premier lancement : écrans de bienvenue ; sinon : accueil.
  String _nextRoute() => ref.read(onboardingStoreProvider).seen
      ? AppRoutes.feed
      : AppRoutes.welcome;
}
