import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Pastille de filtre : dégradé quand elle est choisie.
class PsFilterChip extends StatelessWidget {
  const PsFilterChip({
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
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: AnimatedContainer(
            duration: PsDurations.panel,
            height: 40,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: selected ? PsBrand.vivid : null,
              color: selected ? null : PsBrand.fieldFill,
              border: selected ? null : Border.all(color: PsBrand.fieldBorder),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.white : PsBrand.bodyText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
