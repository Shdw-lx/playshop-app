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
import 'package:playshop_app/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:playshop_app/features/auth/presentation/widgets/onboarding/onboarding_widgets.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';
import 'package:playshop_app/shared/widgets/ps_lattice.dart';
import 'package:playshop_app/shared/widgets/fill_reveal_logo.dart';

const _holdAfterFull = Duration(milliseconds: 300);
const _exitDuration = Duration(milliseconds: 350);
const _ambientDuration = Duration(seconds: 12);
const _glyphOpacity = 0.07;
const _latticeSpacing = 28.0;
const _latticeFadeStart = 0.66;
const _latticeFadeEnd = 0.92;
const _logoHeight = 72.0;
const _holdSplash = bool.fromEnvironment('HOLD_SPLASH');

/// Splash / onboarding entry screen for first-time users.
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
    duration: _ambientDuration,
  );
  int _page = 0;

  bool get _isLast => _page == _count - 1;

  double get _currentPage =>
      _controller.hasClients && _controller.position.haveDimensions
      ? (_controller.page ?? _page.toDouble())
      : _page.toDouble();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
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
    final milliseconds = 650 + 150 * ((target - current).abs() - 1);
    _controller.animateToPage(
      target,
      duration: A11y.motion(context, Duration(milliseconds: milliseconds)),
      curve: Curves.easeInOutCubicEmphasized,
    );
  }

  void _go(int delta) => _goTo(_page + delta);

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.arrowRight ||
        event.logicalKey == LogicalKeyboardKey.pageDown) {
      _go(1);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
        event.logicalKey == LogicalKeyboardKey.pageUp) {
      _go(-1);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _next() {
    if (_isLast) {
      _finish(AppRoutes.feed);
    } else {
      _go(1);
    }
  }

  List<OnboardingSlide> _slides(AppLocalizations l10n) => [
    OnboardingSlide(
      image: 'assets/onboarding/welcome_1.webp',
      line1: l10n.onboarding1Line1,
      accent: l10n.appName,
      accentKind: OnboardingAccent.gradient,
      accentScale: 1.8,
      body: l10n.onboarding1Body,
    ),
    OnboardingSlide(
      image: 'assets/onboarding/welcome_2.webp',
      line1: l10n.onboarding2Line1,
      prefix: l10n.onboarding2Prefix,
      accent: l10n.onboarding2Accent,
      accentKind: OnboardingAccent.amber,
      body: l10n.onboarding2Body,
    ),
    OnboardingSlide(
      image: 'assets/onboarding/welcome_3.webp',
      line1: l10n.onboarding3Line1,
      prefix: l10n.onboarding3Prefix,
      accent: l10n.onboarding3Accent,
      accentKind: OnboardingAccent.blue,
      body: l10n.onboarding3Body,
    ),
    OnboardingSlide(
      image: 'assets/onboarding/welcome_4.webp',
      line1: l10n.onboarding4Line1,
      prefix: l10n.onboarding4Prefix,
      accent: l10n.appName,
      accentKind: OnboardingAccent.gradient,
      accentScale: 1.3,
      body: l10n.onboarding4Body,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final slides = _slides(l10n);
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
                Positioned.fill(
                  child: IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _ambient,
                      builder: (_, _) => CustomPaint(
                        painter: OnboardingSparklePainter(
                          time: _ambient.value,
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
                            OnboardingTopPill(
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
                          onPageChanged: (index) => setState(() => _page = index),
                          itemBuilder: (_, index) => AnimatedBuilder(
                            animation: Listenable.merge([_controller, _ambient]),
                            builder: (_, _) {
                              final page = _controller.hasClients &&
                                      _controller.position.haveDimensions
                                  ? _controller.page ?? _page.toDouble()
                                  : _page.toDouble();
                              return OnboardingSlideView(
                                slides[index],
                                delta: (page - index).clamp(-1.0, 1.0),
                                time: _ambient.value,
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: PsSpacing.md),
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (_, _) => OnboardingDropIndicator(
                          page: _currentPage,
                          count: _count,
                          colors: [for (final slide in slides) slide.dotColor],
                          onSelect: _goTo,
                          labelOf: (index) => '${index + 1} / $_count',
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
                if (_holdSplash)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ExcludeSemantics(
                        child: CustomPaint(
                          painter: LatticePainter(
                            time: _ambient,
                            spacing: _latticeSpacing,
                            fadeStart: _latticeFadeStart,
                            fadeEnd: _latticeFadeEnd,
                            lineColor: PsBrand.waveLight.withValues(alpha: 0.22),
                            glowColor: PsBrand.waveLight,
                            animate: true,
                          ),
                        ),
                      ),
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
