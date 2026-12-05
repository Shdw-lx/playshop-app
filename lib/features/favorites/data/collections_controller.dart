import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/favorites/data/favorite_providers.dart';
import 'package:playshop_app/features/favorites/data/favorite_repository.dart';
import 'package:playshop_app/features/favorites/data/favorites_migration.dart';
import 'package:playshop_app/features/favorites/domain/favorite_collection.dart';
import 'package:playshop_app/features/favorites/domain/favorite_ref.dart';

/// Collections de favoris, privées, sur le serveur.
class CollectionsController extends Notifier<List<FavoriteCollection>> {
  FavoriteRepository get _repo => ref.read(favoriteRepositoryProvider);

  @override
  List<FavoriteCollection> build() {
    ref.watch(sessionControllerProvider);
    _load();
    return const [];
  }

  Future<void> _load() async {
    try {
      await migrateLocalFavorites(_repo);
      final list = await _repo.collections();
      final keys = await Future.wait([
        for (final c in list)
          _repo.collectionKeys(c.id).catchError((Object _) => <String>[]),
      ]);
      if (!ref.mounted) return;
      state = [
        for (var i = 0; i < list.length; i++)
          // Le serveur donne le plus récent d'abord : on inverse.
          list[i].copyWith(keys: keys[i].reversed.toList()),
      ];
    } catch (_) {
      // Hors ligne ou non connecté : aucune collection pour l'instant.
    }
  }

  /// Renvoie l'identifiant créé, ou null si le serveur a refusé.
  Future<String?> create(String name) async {
    try {
      final c = await _repo.createCollection(name.trim());
      state = [...state, c];
      return c.id;
    } catch (_) {
      return null;
    }
  }

  /// Renvoie faux si la suppression a échoué (la collection reste).
  Future<bool> delete(String id) async {
    try {
      await _repo.deleteCollection(id);
    } catch (_) {
      return false;
    }
    state = [
      for (final c in state)
        if (c.id != id) c,
    ];
    return true;
  }

  void _patch(String id, String key, bool on) {
    state = [
      for (final c in state)
        if (c.id == id)
          c.copyWith(
            keys: on
                ? [...c.keys, key]
                : [
                    for (final k in c.keys)
                      if (k != key) k,
                  ],
          )
        else
          c,
    ];
  }

  /// Met ou retire un favori d'une collection (annulé si le serveur refuse).
  Future<void> toggleIn(String id, String key) async {
    final c = state.where((c) => c.id == id).firstOrNull;
    if (c == null) return;
    final on = !c.keys.contains(key);
    _patch(id, key, on);
    try {
      await _repo.setInCollection(id, FavoriteRef.fromKey(key), on);
    } catch (_) {
      if (ref.mounted) _patch(id, key, !on);
    }
  }
}

final collectionsProvider =
    NotifierProvider<CollectionsController, List<FavoriteCollection>>(
      CollectionsController.new,
    );
