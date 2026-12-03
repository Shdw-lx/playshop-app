import 'package:flutter/widgets.dart';

/// Les trois familles d'écran de l'app.
enum ScreenSize {
  /// Téléphone.
  compact,

  /// Petite tablette, fenêtre étroite.
  medium,

  /// Grande tablette, ordinateur.
  expanded;

  static const mediumFrom = 700.0;
  static const expandedFrom = 1100.0;

  static ScreenSize fromWidth(double width) => width >= expandedFrom
      ? expanded
      : width >= mediumFrom
      ? medium
      : compact;

  static ScreenSize of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);

  bool get isCompact => this == compact;
  bool get isExpanded => this == expanded;

  /// Écran assez large pour afficher deux panneaux côte à côte.
  bool get hasTwoPanes => this != compact;
}
