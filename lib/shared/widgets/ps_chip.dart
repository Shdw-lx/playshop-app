import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Pilule de filtre : actif = dégradé néon, inactif = verre.
class PsChip extends StatelessWidget {
  const PsChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    const shape = BorderRadius.all(Radius.circular(18));

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: PsDurations.panel,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: shape,
          gradient: selected ? PsGradients.primary : null,
          color: selected ? null : PsGlass.fill,
          border: selected ? null : Border.all(color: const Color(0x1FFFFFFF)),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: shape,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: PsText.secondary.copyWith(
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : p.textPrimary,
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
