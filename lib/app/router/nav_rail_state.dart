import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Choix de l'utilisateur pour le menu latéral : nul = automatique selon la
/// largeur de l'écran, sinon déplié (vrai) ou replié (faux).
class NavRailExtendedNotifier extends Notifier<bool?> {
  @override
  bool? build() => null;

  void toggle({required bool currentlyExtended}) => state = !currentlyExtended;
}

final navRailExtendedProvider =
    NotifierProvider<NavRailExtendedNotifier, bool?>(
      NavRailExtendedNotifier.new,
    );
