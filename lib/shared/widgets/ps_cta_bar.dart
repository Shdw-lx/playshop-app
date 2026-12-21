import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Bouton principal dans une pilule de verre (« Suivant », « Publier »).
class PsCtaBar extends StatelessWidget {
  const PsCtaBar({
    super.key,
    required this.label,
    required this.onPressed,
    this.dimmed = false,
  });

  final String label;
  final VoidCallback onPressed;

  /// Seulement visuel : le bouton reste touchable (pour expliquer pourquoi).
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: PsColors.surfaceGlass,
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: PsColors.white10),
      ),
      child: Opacity(
        opacity: dimmed ? .5 : 1,
        child: Semantics(
          button: true,
          child: Material(
            color: Colors.transparent,
            clipBehavior: Clip.antiAlias,
            shape: const StadiumBorder(),
            child: Ink(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [PsColors.accent, PsColors.accentBlue],
                ),
              ),
              child: InkWell(
                onTap: onPressed,
                child: SizedBox(
                  height: 52,
                  width: double.infinity,
                  child: Center(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: PsColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
