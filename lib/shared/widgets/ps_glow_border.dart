import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Carte « verre sombre » à bordure fine en dégradé et halo discret.
/// [selected] renforce bordure et halo. Avec [onTap], toute la carte réagit.
class PsGlowBorder extends StatelessWidget {
  const PsGlowBorder({
    super.key,
    required this.child,
    this.radius = 22,
    this.padding = const EdgeInsets.all(16),
    this.selected = false,
    this.glow = true,
    this.borderWidth = 1.2,
    this.onTap,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final bool selected;
  final bool glow;
  final double borderWidth;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final inner = BorderRadius.circular(radius - borderWidth);
    return Container(
      padding: EdgeInsets.all(borderWidth),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: selected ? PsBrand.neonBorderStrong : PsBrand.neonBorder,
        boxShadow: glow
            ? [
                BoxShadow(
                  color: PsBrand.vividStart.withValues(
                    alpha: selected ? .38 : .16,
                  ),
                  blurRadius: selected ? 28 : 20,
                  spreadRadius: -2,
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: inner,
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: PsBrand.cardFill),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
