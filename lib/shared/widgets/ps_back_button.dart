import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';
import 'package:playshop_app/shared/widgets/pane_scope.dart';

/// Bouton retour unique de l'app : flèche seule, zone de clic de 44 px.
/// [circled] ajoute un petit cercle en verre et passe la flèche en blanc :
/// à réserver aux écrans où le bouton est posé sur une image (bannière).
class PsBackButton extends StatelessWidget {
  const PsBackButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.circled = false,
  });

  final String label;
  final VoidCallback onPressed;
  final bool circled;

  @override
  Widget build(BuildContext context) {
    if (PaneScope.isEmbedded(context)) return const SizedBox.shrink();
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: circled
                ? Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: PsBrand.glassFill,
                      border: Border.all(color: PsBrand.glassBorder),
                    ),
                    child: const Center(
                      child: PsIcon(
                        PsIconName.arrowLeft,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  )
                : const PsIcon(PsIconName.arrowLeft, size: 20),
          ),
        ),
      ),
    );
  }
}
