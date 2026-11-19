import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/features/favorites/domain/favorite_ref.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Éléments gardés (privés, sur l'appareil pour l'instant). Le plus récent
/// est le dernier de l'ensemble.
class FavoritesController extends Notifier<Set<String>> {
  static const _key = 'favorites.mine';

  @override
  Set<String> build() {
    _load();
    return const {};
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList(_key);
      if (saved != null) state = {...saved, ...state};
    } catch (_) {
      // Pas de stockage : on part d'une liste vide.
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key, state.toList());
    } catch (_) {}
  }

  /// Garde ou retire. Renvoie vrai si l'élément vient d'être gardé.
  Future<bool> toggle(FavoriteRef item) async {
    final next = {...state};
    final added = next.add(item.key);
    if (!added) next.remove(item.key);
    state = next;
    await _save();
    return added;
  }

  Future<void> clear() async {
    state = const {};
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (_) {}
  }
}

final favoritesProvider = NotifierProvider<FavoritesController, Set<String>>(
  FavoritesController.new,
);

/// Vrai si l'élément (clé « offer:123 ») est gardé.
final isFavoriteProvider = Provider.autoDispose.family<bool, String>(
  (ref, key) => ref.watch(favoritesProvider).contains(key),
);
