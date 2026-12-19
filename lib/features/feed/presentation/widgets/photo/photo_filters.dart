import 'package:playshop_app/app/l10n/generated/app_localizations.dart';

/// Outils de la barre du bas (P1). Seuls Recadrer et Filtre sont actifs.
enum PhotoTool { crop, filter, adjust, text, effects }

/// Formats de recadrage ; `null` = celui de la photo.
enum PhotoRatio {
  original(null),
  square(1),
  portrait(4 / 5),
  tall(3 / 4),
  wide(16 / 9);

  const PhotoRatio(this.value);
  final double? value;

  String label(AppLocalizations l10n) => switch (this) {
    original => l10n.photoRatioOriginal,
    square => '1:1',
    portrait => '4:5',
    tall => '3:4',
    wide => '16:9',
  };
}

/// Filtres : matrices de couleur appliquées à l'écran puis « cuites »
/// dans les pixels au moment de valider.
enum PhotoFilter {
  original,
  bright,
  warm,
  cool,
  matte,
  mono;

  List<double> get matrix => switch (this) {
    original => _identity,
    bright => _saturation(1.3),
    warm => const [
      1.08, 0, 0, 0, 8, //
      0, 1, 0, 0, 0,
      0, 0, .9, 0, -6,
      0, 0, 0, 1, 0,
    ],
    cool => const [
      .92, 0, 0, 0, -4, //
      0, 1, 0, 0, 2,
      0, 0, 1.1, 0, 8,
      0, 0, 0, 1, 0,
    ],
    matte => const [
      .88, 0, 0, 0, 22, //
      0, .88, 0, 0, 22,
      0, 0, .88, 0, 22,
      0, 0, 0, 1, 0,
    ],
    mono => _saturation(0),
  };

  String label(AppLocalizations l10n) => switch (this) {
    original => l10n.photoRatioOriginal,
    bright => l10n.photoFilterBright,
    warm => l10n.photoFilterWarm,
    cool => l10n.photoFilterCool,
    matte => l10n.photoFilterMatte,
    mono => l10n.photoFilterMono,
  };
}

const _identity = <double>[
  1, 0, 0, 0, 0, //
  0, 1, 0, 0, 0,
  0, 0, 1, 0, 0,
  0, 0, 0, 1, 0,
];

List<double> _saturation(double s) => [
  .213 + .787 * s, .715 - .715 * s, .072 - .072 * s, 0, 0, //
  .213 - .213 * s, .715 + .285 * s, .072 - .072 * s, 0, 0,
  .213 - .213 * s, .715 - .715 * s, .072 + .928 * s, 0, 0,
  0, 0, 0, 1, 0,
];
