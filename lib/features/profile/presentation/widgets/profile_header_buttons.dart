import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Pastille en verre (36 px visibles, zone de clic de 44 px).
class ProfileGlassIconBody extends StatelessWidget {
  const ProfileGlassIconBody({super.key, required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 44,
    height: 44,
    child: Center(
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: PsBrand.glassFill,
          border: Border.all(color: PsBrand.glassBorder),
        ),
        child: Icon(icon, size: 18, color: Colors.white),
      ),
    ),
  );
}

class ProfileGlassIcon extends StatelessWidget {
  const ProfileGlassIcon({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: ProfileGlassIconBody(icon: icon),
    ),
  );
}

/// Petit bouton « Modifier le profil » en dégradé.
class ProfileSmallGradientButton extends StatelessWidget {
  const ProfileSmallGradientButton({
    super.key,
    required this.label,
    required this.onTap,
  });
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: Material(
      color: Colors.transparent,
      child: Ink(
        decoration: const ShapeDecoration(
          gradient: PsBrand.vivid,
          shape: StadiumBorder(),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Center(
                widthFactor: 1,
                child: ExcludeSemantics(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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
