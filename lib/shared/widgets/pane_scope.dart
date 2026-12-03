import 'package:flutter/widgets.dart';

/// Placé autour d'une page affichée dans un panneau (et non plein écran) :
/// ses boutons « retour » se cachent et elle ne quitte pas l'écran à la fin.
class PaneScope extends InheritedWidget {
  const PaneScope({super.key, required super.child});

  static bool isEmbedded(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PaneScope>() != null;

  @override
  bool updateShouldNotify(PaneScope oldWidget) => false;
}
