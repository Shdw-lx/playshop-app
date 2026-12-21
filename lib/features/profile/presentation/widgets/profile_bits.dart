import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Barre grise de chargement (squelette).
class ProfileSkeletonBar extends StatelessWidget {
  const ProfileSkeletonBar({super.key, required this.width, this.height = 16});
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .09),
      borderRadius: BorderRadius.circular(8),
    ),
  );
}

/// Texte italique cliquable : « Ajouter un nom », « Ajouter une bio »…
class ProfileAddHint extends StatelessWidget {
  const ProfileAddHint({
    super.key,
    required this.label,
    required this.onTap,
    this.fontSize = 15,
  });
  final String label;
  final VoidCallback onTap;
  final double fontSize;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(8),
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        label,
        style: TextStyle(
          fontSize: fontSize,
          fontStyle: FontStyle.italic,
          color: PsBrand.link,
        ),
      ),
    ),
  );
}
