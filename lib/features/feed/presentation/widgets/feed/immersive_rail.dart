import 'package:flutter/material.dart';

/// Colonne verticale de boutons (cœur, commentaires, garder, partager).
class ImmersiveRail extends StatelessWidget {
  const ImmersiveRail({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 14,
      children: children,
    );
  }
}

/// Icône + nombre (s'il y en a) ou libellé dessous, comme sur la maquette.
class RailButton extends StatelessWidget {
  const RailButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.count,
  });

  final Widget icon;
  final String label;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final n = count;
    final text = (n != null && n > 0) ? '$n' : label;
    return Semantics(
      button: true,
      label: (n != null && n > 0) ? '$label, $n' : label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 32,
        child: SizedBox(
          width: 80,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              icon,
              const SizedBox(height: 3),
              Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  shadows: [Shadow(blurRadius: 6, color: Colors.black87)],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
