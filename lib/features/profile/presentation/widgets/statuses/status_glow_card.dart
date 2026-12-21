import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Carte de statut : lueurs dans les quatre coins. Si le statut est [active] :
/// liseré orange → violet, lueurs plus fortes, halo et léger « souffle ».
class StatusGlowCard extends StatefulWidget {
  const StatusGlowCard({
    super.key,
    required this.child,
    required this.active,
    this.padding = EdgeInsets.zero,
    this.radius = 22,
  });

  final Widget child;
  final bool active;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  State<StatusGlowCard> createState() => _StatusGlowCardState();
}

class _StatusGlowCardState extends State<StatusGlowCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(StatusGlowCard old) {
    super.didUpdateWidget(old);
    _sync();
  }

  /// Le souffle ne tourne que pour un statut actif, et pas si l'utilisateur
  /// a demandé de réduire les animations.
  void _sync() {
    final animate = widget.active && !MediaQuery.disableAnimationsOf(context);
    if (animate) {
      if (!_pulse.isAnimating) _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
      _pulse.value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.radius;
    final active = widget.active;
    final orange = PsBrand.amber;
    final violet = PsBrand.violet;

    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        final k = active
            ? .7 + .3 * Curves.easeInOut.transform(_pulse.value)
            : 1.0;
        final strength = (active ? .34 : .13) * k;

        Widget glow(Alignment at, Color c, double alpha) => Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: at,
                radius: .85,
                colors: [
                  c.withValues(alpha: alpha),
                  c.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        );

        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(r),
            gradient: active
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [orange, violet],
                  )
                : PsBrand.cardBorder,
            boxShadow: [
              BoxShadow(
                color: (active ? orange : violet).withValues(
                  alpha: active ? .22 * k : .12,
                ),
                blurRadius: 26,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(active ? 1.6 : 1),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(r - 1),
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(gradient: PsBrand.cardFill),
                    ),
                  ),
                  glow(Alignment.topLeft, orange, strength),
                  glow(Alignment.bottomRight, violet, strength),
                  glow(Alignment.topRight, violet, strength * .8),
                  glow(Alignment.bottomLeft, orange, strength * .8),
                  Padding(padding: widget.padding, child: widget.child),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
