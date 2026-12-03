import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/responsive/breakpoints.dart';

/// Quel panneau montrer quand l'écran est trop étroit pour les deux.
enum PsPane { primary, secondary }

/// Deux panneaux côte à côte (liste à gauche, détail à droite) sur grand écran ;
/// un seul panneau sur téléphone, selon [narrowShows].
class PsTwoPane extends StatelessWidget {
  const PsTwoPane({
    super.key,
    required this.primary,
    required this.secondary,
    required this.narrowShows,
    this.primaryWidth = 380,
  });

  final Widget primary;
  final Widget secondary;
  final PsPane narrowShows;
  final double primaryWidth;

  @override
  Widget build(BuildContext context) {
    if (!ScreenSize.of(context).hasTwoPanes) {
      return narrowShows == PsPane.primary ? primary : secondary;
    }
    return Row(
      children: [
        SizedBox(width: primaryWidth, child: primary),
        const VerticalDivider(width: 1, color: PsBrand.fieldBorder),
        Expanded(child: secondary),
      ],
    );
  }
}
