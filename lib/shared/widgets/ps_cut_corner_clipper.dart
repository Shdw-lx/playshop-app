import 'package:flutter/material.dart';

/// Rectangle arrondi avec un seul coin coupé (haut droit), façon étiquette.
class PsCutCornerClipper extends CustomClipper<Path> {
  const PsCutCornerClipper({this.cut = 24, this.radius = 14});
  final double cut;
  final double radius;

  @override
  Path getClip(Size s) {
    final w = s.width;
    final h = s.height;
    return Path()
      ..moveTo(radius, 0)
      ..lineTo(w - cut, 0)
      ..lineTo(w, cut)
      ..lineTo(w, h - radius)
      ..quadraticBezierTo(w, h, w - radius, h)
      ..lineTo(radius, h)
      ..quadraticBezierTo(0, h, 0, h - radius)
      ..lineTo(0, radius)
      ..quadraticBezierTo(0, 0, radius, 0)
      ..close();
  }

  @override
  bool shouldReclip(PsCutCornerClipper old) =>
      old.cut != cut || old.radius != radius;
}
