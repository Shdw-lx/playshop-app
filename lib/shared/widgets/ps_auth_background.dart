import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_backdrop_image.dart';
import 'package:playshop_app/shared/widgets/ps_shop_sparkles.dart';

/// Fond des écrans d'authentification : dégradé sombre, vagues néon en image
/// (si [wave]) et sacs / vêtements / cintres qui flottent (si [sparkles]).
/// Boucle sans saut. Immobile si « réduire les animations ».
class PsAuthBackground extends StatefulWidget {
  const PsAuthBackground({
    super.key,
    required this.child,
    this.wave = true,
    this.sparkles = true,
    this.variant = 0,
  });

  final Widget child;
  final bool wave;
  final bool sparkles;
  final int variant;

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
          if (widget.wave) PsBackdropImage(variant: widget.variant, dim: 0.30),
          if (widget.sparkles)
            Positioned.fill(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _c,
                    builder: (_, _) => CustomPaint(
                      painter: PsShopSparklePainter(
                        t: _c.value,
                        color: PsBrand.diamondSoft,
                      ),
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
