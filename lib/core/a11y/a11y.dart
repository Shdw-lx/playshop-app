import 'package:flutter/widgets.dart';

abstract final class A11y {
  /// Taille minimale d'une zone tactile (dp).
  static const double minTouchTarget = 48;

  /// Vrai si l'utilisateur demande la réduction des animations.
  static bool reduceMotion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// Durée effective : zéro si réduction des mouvements.
  static Duration motion(BuildContext context, Duration d) =>
      reduceMotion(context) ? Duration.zero : d;
}

/// Garantit une zone tactile >= 48dp autour d'un enfant plus petit (icône, etc.).
class MinTouchTarget extends StatelessWidget {
  const MinTouchTarget({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: A11y.minTouchTarget,
          minHeight: A11y.minTouchTarget,
        ),
        child: Center(child: child),
      );
}
