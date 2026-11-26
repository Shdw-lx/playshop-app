import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Façon d'afficher le fil : liste de cartes ou plein écran (style TikTok).
enum FeedLayout { list, immersive }

/// Choix de l'utilisateur, gardé sur l'appareil. Par défaut : plein écran.
class FeedLayoutController extends Notifier<FeedLayout> {
  static const _key = 'settings.feedLayout';

  @override
  FeedLayout build() => FeedLayout.immersive;

  /// Relit le choix gardé. Appelée pendant le splash, avant l'ouverture du fil.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_key);
      for (final layout in FeedLayout.values) {
        if (layout.name == saved) state = layout;
      }
    } catch (_) {
      // Pas de stockage disponible : on reste sur le plein écran.
    }
  }

  Future<void> choose(FeedLayout layout) async {
    state = layout;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, layout.name);
    } catch (_) {}
  }
}

final feedLayoutProvider = NotifierProvider<FeedLayoutController, FeedLayout>(
  FeedLayoutController.new,
);
