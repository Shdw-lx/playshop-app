import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Bouton rond en verre (retour, modifier…), 44 px comme les maquettes.
class PsRoundButton extends StatelessWidget {
  const PsRoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: PsGlass.fill,
        shape: const CircleBorder(side: BorderSide(color: PsGlass.border)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 24, color: context.ps.textPrimary),
          ),
        ),
      ),
    );
  }
}
