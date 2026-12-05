import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/ps_assets.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/a11y/a11y.dart';

/// Image de fond (vagues néon) : paysage si la zone est plus large que haute,
/// portrait sinon. Voile sombre pour garder le texte lisible, dérive très
/// lente. Immobile si « réduire les animations ». Si l'image est introuvable,
/// on ne dessine rien : le dégradé du parent reste visible.
class PsBackdropImage extends StatefulWidget {
  const PsBackdropImage({
    super.key,
    this.variant = 0,
    this.dim = 0.40,
    this.drift = true,
  });

  final int variant;
  final double dim;
  final bool drift;

  @override
  State<PsBackdropImage> createState() => _PsBackdropImageState();
}

class _PsBackdropImageState extends State<PsBackdropImage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 40),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.drift || A11y.reduceMotion(context)) {
      _c
        ..stop()
        ..value = 0.5;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) {
          final size = box.biggest;
          final wide = size.width > size.height;
          final path = PsAssets.backdrop(wide: wide, variant: widget.variant);
          return Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (_, child) {
                    final v = Curves.easeInOut.transform(_c.value);
                    return Transform.translate(
                      offset: Offset(
                        (v - .5) * size.width * .02,
                        (v - .5) * size.height * .015,
                      ),
                      child: Transform.scale(
                        scale: 1.05 + .03 * v,
                        child: child,
                      ),
                    );
                  },
                  child: Image.asset(
                    path,
                    fit: BoxFit.cover,
                    cacheWidth: wide ? 1920 : 1080,
                    filterQuality: FilterQuality.medium,
                    gaplessPlayback: true,
                    excludeFromSemantics: true,
                    frameBuilder: (_, child, frame, sync) => AnimatedOpacity(
                      opacity: sync || frame != null ? 1 : 0,
                      duration: PsDurations.decorative,
                      child: child,
                    ),
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
              ColoredBox(color: PsBrand.inkDeep.withValues(alpha: widget.dim)),
            ],
          );
        },
      ),
    );
  }
}
