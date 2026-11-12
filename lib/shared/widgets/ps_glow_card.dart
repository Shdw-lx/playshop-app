import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Carte « verre sombre » : fond dégradé, liseré lumineux, légère lueur.
/// Le contenu est découpé aux coins (une image peut aller bord à bord).
class PsGlowCard extends StatelessWidget {
  const PsGlowCard({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = 22,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: PsBrand.cardBorder,
        boxShadow: [
          BoxShadow(
            color: PsBrand.violet.withValues(alpha: .12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(1),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius - 1),
          child: DecoratedBox(
            decoration: const BoxDecoration(gradient: PsBrand.cardFill),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}
