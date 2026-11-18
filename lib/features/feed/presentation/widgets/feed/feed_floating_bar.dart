import 'dart:ui';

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
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14 * t, sigmaY: 14 * t),
        child: ColoredBox(
          color: Color.fromRGBO(12, 6, 36, .42 * t),
          child: SafeArea(bottom: false, child: FeedHeader(showName: showName)),
        ),
      ),
    );
  }
}
