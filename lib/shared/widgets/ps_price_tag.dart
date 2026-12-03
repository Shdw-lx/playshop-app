import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Prix en forme d'étiquette (pointe à gauche), comme sur la maquette.
class PsPriceTag extends StatelessWidget {
  const PsPriceTag(this.label, {super.key, this.fontSize = 12});

  final String label;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: const _TagClipper(),
      child: Container(
        color: PsBrand.amber,
        padding: const EdgeInsets.fromLTRB(17, 5, 10, 5),
        child: Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1A1033),
          ),
        ),
      ),
    );
  }
}

class _TagClipper extends CustomClipper<Path> {
  const _TagClipper();

  @override
  Path getClip(Size size) => Path()
    ..moveTo(9, 0)
    ..lineTo(size.width, 0)
    ..lineTo(size.width, size.height)
    ..lineTo(9, size.height)
    ..lineTo(0, size.height / 2)
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> old) => false;
}
