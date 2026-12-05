import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/network/dio_client.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/favorites/data/favorite_repository.dart';
import 'package:playshop_app/features/favorites/data/favorites_migration.dart';
import 'package:playshop_app/features/favorites/domain/favorite_ref.dart';

final favoriteRepositoryProvider = Provider<FavoriteRepository>(
  (ref) => FavoriteRepository(ref.watch(dioProvider)),
);

/// Éléments gardés (privés, sur le serveur). Le plus récent est le dernier
/// de l'ensemble. Un autre compte = un chargement neuf.
class FavoritesController extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    ref.watch(sessionControllerProvider);
    _load();
    return const {};
  }

  Future<void> _load() async {
    try {
      final repo = ref.read(favoriteRepositoryProvider);
      await migrateLocalFavorites(repo);
      final keys = await repo.keys();
      if (!ref.mounted) return;
      // Le serveur donne le plus récent d'abord : on inverse.
      state = {...keys.reversed, ...state};
    } catch (_) {
      // Hors ligne ou non connecté : liste vide, rechargée à la reconnexion.
    }
  }

  void _set(String key, bool on) {
    final next = {...state};
    if (on) {
      next.add(key);
    } else {
      next.remove(key);
    }
    state = next;
  }

  /// Garde ou retire. Renvoie vrai si l'élément vient d'être gardé.
  /// En cas d'échec, l'état est remis comme avant et l'erreur est relancée.
  Future<bool> toggle(FavoriteRef item) async {
    final on = !state.contains(item.key);
    _set(item.key, on);
    try {
      await ref.read(favoriteRepositoryProvider).setFavorite(item, on);
    } catch (_) {
      if (ref.mounted) _set(item.key, !on);
      rethrow;
    }
    return on;
  }

  /// Vide la liste locale (déconnexion). Rien n'est supprimé sur le serveur.
  void clear() => state = const {};
}

final favoritesProvider = NotifierProvider<FavoritesController, Set<String>>(
  FavoritesController.new,
);

/// Vrai si l'élément (clé « offer:123 ») est gardé.
final isFavoriteProvider = Provider.autoDispose.family<bool, String>(
  (ref, key) => ref.watch(favoritesProvider).contains(key),
);
