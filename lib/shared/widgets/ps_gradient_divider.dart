import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Trait lumineux fin en dégradé (transparent → violet → bleu → transparent),
/// à poser sous un titre. Sans [width], il prend toute la largeur.
class PsGradientDivider extends StatelessWidget {
  const PsGradientDivider({
    super.key,
    this.width,
    this.height = 1.5,
    this.glow = true,
  });

  final double? width;
  final double height;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(height),
          gradient: PsBrand.neonLine,
          boxShadow: glow
              ? [
                  BoxShadow(
                    color: PsBrand.vividStart.withValues(alpha: .45),
                    blurRadius: 8,
                  ),
                ]
              : null,
        ),
      ),
    );
  }
}
