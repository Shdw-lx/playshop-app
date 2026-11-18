import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Façon d'afficher le fil : liste de cartes ou plein écran (style TikTok).
enum FeedLayout { list, immersive }

/// Choix de l'utilisateur, gardé sur l'appareil.
class FeedLayoutController extends Notifier<FeedLayout> {
  static const _key = 'settings.feedLayout';

  @override
  FeedLayout build() {
    _load();
    return FeedLayout.list;
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString(_key) == FeedLayout.immersive.name) {
        state = FeedLayout.immersive;
      }
    } catch (_) {
      // Pas de stockage disponible : on reste sur la liste.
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
