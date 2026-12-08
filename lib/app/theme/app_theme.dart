import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

abstract final class AppTheme {
  static ThemeData get light => _build(PsPalette.light);
  static ThemeData get dark => _build(PsPalette.dark);

  static ThemeData _build(PsPalette p) {
    final scheme = ColorScheme(
      brightness: p.brightness,
      primary: p.accent,
      onPrimary: p.onAccent,
      secondary: p.accentBlue,
      onSecondary: Colors.white,
      tertiary: p.accentViolet,
      error: p.danger,
      onError: Colors.white,
      surface: p.surface,
      onSurface: p.textPrimary,
      onSurfaceVariant: p.textSecondary,
      outline: p.border,
      surfaceContainerHighest: p.surfaceRaised,
    );

    // 'PlusJakartaSans' : police recommandée par le cahier (à confirmer). À déclarer dans
    // pubspec.yaml (assets de police) ; repli sur la police système sinon.
    final base = ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      colorScheme: scheme,
      fontFamily: 'PlusJakartaSans',
    );

    return base.copyWith(
      scaffoldBackgroundColor: p.background,
      textTheme: base.textTheme.apply(
        bodyColor: p.textPrimary,
        displayColor: p.textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PsRadius.lg),
          side: BorderSide(color: p.border),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        constraints: BoxConstraints(maxWidth: 640),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(PsSizes.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PsRadius.md),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(PsSizes.buttonHeight),
          side: BorderSide(color: p.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(PsRadius.md),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PsRadius.md),
          borderSide: BorderSide(color: p.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PsRadius.md),
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(PsRadius.md),
          borderSide: BorderSide(color: p.accent, width: 2),
        ),
      ),
      dividerTheme: DividerThemeData(color: p.border, space: 1),
    );
  }
}
