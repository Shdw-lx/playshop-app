import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Pastille de verre verticale (cœur, commentaires, garder, partager).
class ImmersiveRail extends StatelessWidget {
  const ImmersiveRail({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: PsColors.surfaceGlassStrong,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: PsColors.white14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 14,
        children: children,
      ),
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
          width: 52,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 3,
            children: [
              icon,
              Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Avatar de l'auteur (46) avec le « + » bleu pour suivre, au-dessus de la
/// colonne d'actions (maquette I1).
class ImmersiveLeadAvatar extends StatelessWidget {
  const ImmersiveLeadAvatar({
    super.key,
    required this.avatar,
    required this.onOpen,
    required this.onFollow,
    required this.followLabel,
  });

  final Widget avatar;
  final VoidCallback onOpen;
  final VoidCallback onFollow;
  final String followLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 46,
      height: 52,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          GestureDetector(onTap: onOpen, child: avatar),
          Positioned(
            left: 14,
            bottom: 0,
            child: Semantics(
              button: true,
              label: followLabel,
              child: GestureDetector(
                onTap: onFollow,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: PsColors.accentBlue,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF0B0B0F),
                      width: 2,
                    ),
                  ),
                  child: const Icon(Icons.add, size: 12, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
