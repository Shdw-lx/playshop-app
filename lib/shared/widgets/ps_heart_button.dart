import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Cœur de favori posé sur une photo (pastille de verre).
class PsHeartButton extends StatelessWidget {
  const PsHeartButton({
    super.key,
    required this.active,
    required this.onTap,
    required this.label,
  });

  final bool active;
  final VoidCallback onTap;

  /// Texte lu par les lecteurs d'écran (« Ajouter aux favoris »…).
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.ps;

    return Semantics(
      button: true,
      toggled: active,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: AnimatedContainer(
              duration: PsDurations.icon,
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: active
                    ? p.danger.withValues(alpha: 0.22)
                    : const Color(0x66000000),
                border: Border.all(
                  color: active
                      ? p.danger.withValues(alpha: 0.6)
                      : const Color(0x33FFFFFF),
                ),
              ),
              child: AnimatedSwitcher(
                duration: PsDurations.icon,
                transitionBuilder: (child, anim) =>
                    ScaleTransition(scale: anim, child: child),
                child: Icon(
                  active
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  key: ValueKey(active),
                  size: 18,
                  color: active ? p.danger : Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
