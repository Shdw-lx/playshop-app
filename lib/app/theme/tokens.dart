import 'package:flutter/material.dart';

/// Tokens de design centralisés (cahier §16/§39). Aucune couleur, durée ou
/// espacement en dur dans les écrans : tout passe par ce fichier.
///
/// PROVISOIRE : valeurs dérivées des icônes signature et des maquettes
/// (charbon/graphite + indigo/bleu). À remplacer/valider par la charte finale ;
/// contrastes WCAG à vérifier.
@immutable
class PsPalette {
  const PsPalette({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.onAccent,
    required this.accentBlue,
    required this.accentViolet,
    required this.warm,
    required this.success,
    required this.warning,
    required this.danger,
  });

  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color onAccent;
  final Color accentBlue;
  final Color accentViolet;
  final Color warm;
  final Color success;
  final Color warning;
  final Color danger;

  // Valeurs relevées sur les maquettes (basse résolution) : à confirmer.
  static const dark = PsPalette(
    brightness: Brightness.dark,
    background: Color(0xFF0B0A0F),
    surface: Color(0xFF14151A),
    surfaceRaised: Color(0xFF18171F),
    border: Color(0xFF29222F),
    textPrimary: Color(0xFFF2F0FA),
    textSecondary: Color(0xFF8D8AA3),
    accent: Color(0xFF7657F5),
    onAccent: Color(0xFFFFFFFF),
    accentBlue: Color(0xFF398DEB),
    accentViolet: Color(0xFFB56BFF),
    warm: Color(0xFFF7B84F),
    success: Color(0xFF3FBF7F),
    warning: Color(0xFFF7B84F),
    danger: Color(0xFFFF6B6B),
  );

  static const light = PsPalette(
    brightness: Brightness.light,
    background: Color(0xFFF7F6FB),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFF0EEF8),
    border: Color(0xFFE2DEF0),
    textPrimary: Color(0xFF15121F),
    textSecondary: Color(0xFF5B5670),
    accent: Color(0xFF6244E8),
    onAccent: Color(0xFFFFFFFF),
    accentBlue: Color(0xFF1F6FCF),
    accentViolet: Color(0xFF9440E6),
    warm: Color(0xFFC77A12),
    success: Color(0xFF1E8F5A),
    warning: Color(0xFFB36B00),
    danger: Color(0xFFC62F2F),
  );
}

abstract final class PsSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

abstract final class PsRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 999;
}

/// Durées de référence du cahier (§16/§39).
abstract final class PsDurations {
  static const press = Duration(milliseconds: 120); // 80–140
  static const icon = Duration(milliseconds: 160); // 120–200
  static const panel = Duration(milliseconds: 200); // 160–220
  static const screen = Duration(milliseconds: 240); // 200–280
  static const detail = Duration(milliseconds: 280); // 220–320
  static const decorative = Duration(milliseconds: 400); // 300–450 max
}

abstract final class PsSizes {
  static const double icon = 24;
  static const double iconLarge = 32;
  static const double buttonHeight = 52;
}

/// Dégradé signature (violet -> bleu), repris des icônes PlayShop.
abstract final class PsGradients {
  static const primary = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFF7641EE), Color(0xFF417CF5)],
  );

  /// Version foncée pour les éléments portant une icône blanche (contraste).
  static const primaryDeep = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5B3FD6), Color(0xFF2F6FD0)],
  );
}

extension PsPaletteContext on BuildContext {
  /// Palette du thème courant : `context.ps.accent`, `context.ps.surface`…
  PsPalette get ps => Theme.of(this).brightness == Brightness.dark
      ? PsPalette.dark
      : PsPalette.light;
}

/// Couleurs de marque des écrans d'accueil et d'authentification
/// (splash, bienvenue, connexion, inscription…). Ces écrans restent sombres
/// dans les deux thèmes : pour retoucher la palette, on change tout ICI.
abstract final class PsBrand {
  // Fond (haut → bas).
  static const welcomeBackgroundTop = Color(0xFF0F0331);
  static const welcomeBackgroundMid = Color(0xFF06021F);
  static const welcomeBackgroundBottom = Color(0xFF040213);
  static const welcomeBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      welcomeBackgroundTop,
      welcomeBackgroundMid,
      welcomeBackgroundBottom,
    ],
    stops: [0, 0.55, 1],
  );

  // Dégradé « vif » (boutons, mot-clé PlayShop).
  static const vividStart = Color(0xFF9314FD);
  static const vividEnd = Color(0xFF2C94FE);
  static const vivid = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [vividStart, vividEnd],
  );

  // Accents des pages de bienvenue.
  static const violet = Color(0xFF7A0AF5);
  static const amber = Color(0xFFFFB900);
  static const blue = Color(0xFF0395FD);

  // Textes et verre dépoli.
  static const dotOff = Color(0xFF2D2152);
  static const bodyText = Color(0xFFD9D4EC);
  static const glassFill = Color(0x1FFFFFFF); // blanc 12 %
  static const glassBorder = Color(0x47FFFFFF); // blanc 28 %

  // Formulaires.
  static const fieldFill = Color(0xFF13102B);
  static const fieldBorder = Color(0xFF2E2A52);
  static const fieldBorderFocus = Color(0xFF8B5CFF);
  static const fieldHint = Color(0xFFB2ADCB);
  static const link = Color(0xFF9B7BFF);
  static const error = Color(0xFFFF6B7A);

  // Vagues du bas et losanges animés.
  static const waveDeep = Color(0xFF2A1670);
  static const waveLight = Color(0xFF4B2BB8);
  static const diamondSoft = Color(0xFFB9A4FF);

  // Image introuvable : fond de secours.
  static const fallbackMedia = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7B3AE8), Color(0xFF4E2B9E), Color(0xFF1F1A4D)],
  );

  // Cartes « verre sombre » du fil : fond dégradé et liseré lumineux subtil.
  static const cardFill = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF15113A), Color(0xFF0D0A26)],
  );
  static const cardBorder = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x598B5CFF), Color(0x1A8B5CFF), Color(0x40FFB900)],
  );

  // Splash.
  static const splashHalo = Color(0xFF301B57);
  static const splashHaloClear = Color(0x00301B57); // même teinte, transparente

  // Dégradés de secours des vignettes (publications sans image).
  static const mediaGradients = <LinearGradient>[
    LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF3B8CFF), Color(0xFF1A2A6B)],
    ),
    LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFF2B245), Color(0xFF8A3E12)],
    ),
    LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF7B3AE8), Color(0xFF1B1040)],
    ),
    LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFB4560F), Color(0xFF4A3322)],
    ),
    LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFF3B8CFF), Color(0xFF7B3AE8)],
    ),
    LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [Color(0xFFF2B245), Color(0xFF7B4CA8)],
    ),
  ];
  // Identité néon : traits fins, bordures lumineuses, voile des fonds image.
  static const inkDeep = Color(0xFF020112);
  static const neonLine = LinearGradient(
    colors: [Color(0x009314FD), vividStart, vividEnd, Color(0x002C94FE)],
    stops: [0, 0.3, 0.7, 1],
  );
  static const neonBorder = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xB39314FD), Color(0x4D5B6BFF), Color(0x992C94FE)],
  );
  static const neonBorderStrong = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [vividStart, vividEnd],
  );
}
