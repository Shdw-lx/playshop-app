import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Bouton « + » de la navigation : pilule en dégradé néon.
class NavCreateButton extends StatelessWidget {
  const NavCreateButton({
    super.key,
    required this.label,
    required this.onTap,
    this.width = 52,
    this.height = 40,
  });

  final String label;
  final VoidCallback onTap;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              gradient: PsGradients.primary,
              borderRadius: BorderRadius.circular(height / 2),
              border: Border.all(color: const Color(0x40FFFFFF)),
              boxShadow: [
                BoxShadow(
                  color: PsGlass.haloViolet.withValues(alpha: 0.45),
                  blurRadius: 14,
                ),
              ],
            ),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
          ),
        ),
      ),
    );
  }
}
