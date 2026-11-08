import 'package:flutter/material.dart';
import 'package:playshop_app/shared/widgets/fill_reveal_logo.dart';

/// Logo « P » seul (le nom répéterait ce que le logo dit déjà).
class PsBrandHeader extends StatelessWidget {
  const PsBrandHeader({super.key, this.logoHeight = 76});

  final double logoHeight;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: FillRevealLogo(progress: 1, height: logoHeight),
    );
  }
}
