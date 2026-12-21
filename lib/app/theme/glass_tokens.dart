import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Tokens du style « verre dépoli » des maquettes glass.
abstract final class PsGlass {
  static const fill = PsColors.surfaceGlass; // #1A1A22 à 55 %
  static const border = PsColors.white10; // blanc 10 %
  static const highlight = Color(0x29FFFFFF); // liseré du haut, blanc 16 %
  static const shadow = PsColors.black40; // noir 40 %
  static const double blur = 22;
  static const double radiusTile = 26;

  // Rayons des maquettes.
  static const double radiusField = 20;
  static const double radiusCard = 22;
  static const double radiusButton = 28;
  static const double radiusDialog = 26;
  static const double radiusSheet = 32;

  // Halos du fond (violet, bleu, ambre).
  static const haloViolet = PsColors.accent;
  static const haloBlue = PsColors.accentBlue;
  static const haloAmber = PsColors.warm;
}
