import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/a11y/a11y.dart';
import 'package:playshop_app/features/auth/data/onboarding_store.dart';
import 'package:playshop_app/shared/utils/money.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';
import 'package:playshop_app/shared/widgets/ps_media_frame.dart';

// Dégradés des cartes (relevés sur les maquettes 02, 03, 04).
const _violetCard = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF7B3AE8), Color(0xFF4E2B9E), Color(0xFF1F1A4D)],
);
const _blueCard = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF3A80EE), Color(0xFF2A55A7), Color(0xFF172758)],
);
const _amberCard = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFB45309), Color(0xFF714120), Color(0xFF2D2C33)],
);

class _Slide {
  const _Slide({
    required this.gradient,
    required this.title,
    required this.body,
    required this.offerTitle,
    required this.offerPriceXaf,
    required this.offerCaption,
  });
  final Gradient gradient;
  final String title;
  final String body;
  final String offerTitle;
  final int offerPriceXaf; // unités entières
  final String offerCaption;
}

class WelcomePage extends ConsumerStatefulWidget {
  const WelcomePage({super.key});

  @override
  ConsumerState<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends ConsumerState<WelcomePage> {
  static const _count = 3;
  final _controller = PageController();
  int _page = 0;

  bool get _isLast => _page == _count - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish(String route) async {
    await ref.read(onboardingStoreProvider).markSeen();
    if (!mounted) return;
    context.go(route);
  }

  void _next() {
    if (_isLast) {
      _finish(AppRoutes.signUp); // « Commencer » -> inscription
      return;
    }
    _controller.nextPage(
      duration: A11y.motion(context, PsDurations.screen),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;

    // Offres d'illustration (maquette) : jamais de vrais tarifs.
    final slides = [
      _Slide(
        gradient: _violetCard,
        title: l10n.onboarding1Title,
        body: l10n.onboarding1Body,
        offerTitle: l10n.onboarding1OfferTitle,
        offerPriceXaf: 18500,
        offerCaption: l10n.onboarding1OfferCaption,
      ),
      _Slide(
        gradient: _blueCard,
        title: l10n.onboarding2Title,
        body: l10n.onboarding2Body,
        offerTitle: l10n.onboarding2OfferTitle,
        offerPriceXaf: 25000,
        offerCaption: l10n.onboarding2OfferCaption,
      ),
      _Slide(
        gradient: _amberCard,
        title: l10n.onboarding3Title,
        body: l10n.onboarding3Body,
        offerTitle: l10n.onboarding3OfferTitle,
        offerPriceXaf: 15000,
        offerCaption: l10n.onboarding3OfferCaption,
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // « Passer » : masqué (mais place conservée) sur la dernière page.
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: PsSpacing.sm),
                child: AnimatedOpacity(
                  opacity: _isLast ? 0 : 1,
                  duration: PsDurations.panel,
                  child: IgnorePointer(
                    ignoring: _isLast,
                    child: ExcludeSemantics(
                      excluding: _isLast,
                      child: TextButton(
                        onPressed: () => _finish(AppRoutes.feed),
                        style: TextButton.styleFrom(
                          foregroundColor: p.textSecondary,
                          minimumSize: const Size(48, 48),
                          textStyle: const TextStyle(fontSize: 14),
                        ),
                        child: Text(l10n.actionSkip),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _count,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => _WelcomeSlide(slides[i]),
              ),
            ),
            const SizedBox(height: PsSpacing.lg),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  for (var i = 0; i < _count; i++) _Dot(active: i == _page),
                ],
              ),
            ),
            const SizedBox(height: PsSpacing.xl),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, PsSpacing.sm),
              child: PsGradientButton(
                label: _isLast ? l10n.actionStart : l10n.actionNext,
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.active});
  final bool active;

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    return AnimatedContainer(
      duration: PsDurations.panel,
      width: active ? 26 : 8,
      height: 8,
      margin: const EdgeInsets.only(right: 7),
      decoration: BoxDecoration(
        color: active ? p.warm : p.textSecondary.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class _WelcomeSlide extends StatelessWidget {
  const _WelcomeSlide(this.slide);
  final _Slide slide;

  // Hauteur approximative du bloc texte (titre + corps + espacements).
  static const _textBlock = 178.0;

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    final locale = Localizations.localeOf(context).languageCode;

    return LayoutBuilder(
      builder: (context, c) {
        final cardHeight = (c.maxHeight - _textBlock)
            .clamp(220.0, double.infinity)
            .toDouble();

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: cardHeight,
                child: PsMediaFrame(
                  gradient: slide.gradient,
                  // imageUrl: plus tard, une vraie image remplace le fond.
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 22),
                      child: _OfferTeaser(
                        title: slide.offerTitle,
                        price: formatMoney(
                          Money(slide.offerPriceXaf, 'XAF'),
                          locale: locale,
                        ),
                        caption: slide.offerCaption,
                        action: AppLocalizations.of(context).actionSee,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              // Hauteurs minimales : la carte garde la même taille d'une page à l'autre.
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: Text(
                  slide.title,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    height: 1.22,
                    letterSpacing: -0.5,
                    color: p.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 66),
                child: Text(
                  slide.body,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.45,
                    color: p.textSecondary,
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

/// Carte « offre » : reste claire même en thème sombre (maquette).
class _OfferTeaser extends StatelessWidget {
  const _OfferTeaser({
    required this.title,
    required this.price,
    required this.caption,
    required this.action,
  });

  final String title;
  final String price;
  final String caption;
  final String action;

  static const _surface = Color(0xFFF8FAFC);
  static const _ink = Color(0xFF0B0B0F);
  static const _priceColor = Color(0xFFB45309);
  static const _muted = Color(0xFF475569);
  static const _actionColor = Color(0xFF7C3AED);
  static const _dash = Color(0xFFCBD5E1);

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: _surface,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 6, color: p.warm),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      const SizedBox(width: 12),
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFEBA73B), Color(0xFFB85A10)],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: _ink,
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                price,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: _priceColor,
                                ),
                              ),
                            ),
                            Text(
                              caption,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                color: _muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 1.5,
                        height: 52,
                        child: CustomPaint(painter: _DashPainter(_dash)),
                      ),
                      SizedBox(
                        width: 76,
                        child: Center(
                          child: Text(
                            action,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: _actionColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.width;
    const dash = 5.0, gap = 4.0;
    for (double y = 0; y < size.height; y += dash + gap) {
      canvas.drawLine(
        Offset(size.width / 2, y),
        Offset(size.width / 2, (y + dash).clamp(0, size.height)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}
