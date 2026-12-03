import 'package:flutter/material.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_header.dart';

/// Barre du haut qui flotte sur le fil : transparente en haut de la page,
/// puis un fond sombre flouté apparaît quand on défile ([progress] de 0 à 1).
class FeedFloatingBar extends StatelessWidget {
  const FeedFloatingBar({
    super.key,
    required this.progress,
    this.showName = true,
  });

  final double progress;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final t = progress.clamp(0.0, 1.0);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.fromRGBO(12, 6, 36, .92 * t),
            Color.fromRGBO(12, 6, 36, .55 * t),
            const Color.fromRGBO(12, 6, 36, 0),
          ],
          stops: const [0, .6, 1],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: FeedHeader(showName: showName),
        ),
      ),
    );
  }
}
