import 'package:flutter/widgets.dart';

/// Présent quand les commentaires s'affichent à côté du média (grand écran) :
/// l'icône commentaire les ouvre/ferme au lieu d'ouvrir le panneau du bas.
class CommentsDock extends InheritedWidget {
  const CommentsDock({super.key, required this.onToggle, required super.child});

  final VoidCallback onToggle;

  static VoidCallback? maybeToggle(BuildContext context) =>
      context.getInheritedWidgetOfExactType<CommentsDock>()?.onToggle;

  static bool isDocked(BuildContext context) => maybeToggle(context) != null;

  static bool of(BuildContext context) => isDocked(context);

  @override
  bool updateShouldNotify(CommentsDock oldWidget) => false;
}
