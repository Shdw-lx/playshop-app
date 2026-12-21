import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Fond flou fait avec une image (celle de l'offre) : décodée en miniature
/// puis agrandie, assombrie pour garder le texte lisible.
class BlurredCover extends StatelessWidget {
  const BlurredCover({
    super.key,
    this.url,
    this.decodeWidth = 48,
    this.dim = .38,
  });

  final String? url;
  final int decodeWidth;
  final double dim;

  @override
  Widget build(BuildContext context) {
    final u = url;
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: PsColors.indigoDeep),
        if (u != null)
          Image.network(
            u,
            fit: BoxFit.cover,
            cacheWidth: decodeWidth,
            filterQuality: FilterQuality.high,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ColoredBox(color: Colors.black.withValues(alpha: dim)),
      ],
    );
  }
}
