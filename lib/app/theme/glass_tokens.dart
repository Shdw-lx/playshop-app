import 'package:flutter/material.dart';

/// Tokens du style « verre dépoli » des maquettes glass.
abstract final class PsGlass {
  static const fill = Color(0x8C1A1A22); // #1A1A22 à 55 %
  static const border = Color(0x1AFFFFFF); // blanc 10 %
  static const highlight = Color(0x29FFFFFF); // liseré du haut, blanc 16 %
  static const shadow = Color(0x66000000); // noir 40 %
  static const double blur = 22;
  static const double radiusTile = 26;

  // Rayons des maquettes.
  static const double radiusField = 20;
  static const double radiusCard = 22;
  static const double radiusButton = 28;
  static const double radiusDialog = 26;
  static const double radiusSheet = 32;

  // Halos du fond (violet, bleu, ambre).
  static const haloViolet = Color(0xFF7C3AED);
  static const haloBlue = Color(0xFF3B82F6);
  static const haloAmber = Color(0xFFF5B544);
}
