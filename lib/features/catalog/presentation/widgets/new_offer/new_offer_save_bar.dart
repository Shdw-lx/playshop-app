import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';

/// Bouton « Enregistrer » du bas de l'écran.
class NewOfferSaveBar extends StatelessWidget {
  const NewOfferSaveBar({
    super.key,
    required this.label,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: AnimatedOpacity(
        duration: PsDurations.panel,
        opacity: busy ? .5 : 1,
        child: PsGradientButton(
          label: label,
          onPressed: onPressed,
          expanded: true,
          gradient: PsBrand.vivid,
          pill: true,
        ),
      ),
    );
  }
}
