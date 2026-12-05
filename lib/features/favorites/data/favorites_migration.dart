import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:playshop_app/features/favorites/data/favorite_repository.dart';
import 'package:playshop_app/features/favorites/domain/favorite_ref.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _favoritesKey = 'favorites.mine';
const _collectionsKey = 'favorites.collections';

/// Erreurs « définitives » : l'élément n'existe plus ou est refusé, inutile
/// de réessayer. Toute autre panne (réseau, 401, 5xx) fait réessayer plus tard.
const _gone = {400, 404, 409, 422};

Future<void>? _running;

/// Envoie au serveur les favoris et collections gardés sur l'appareil avant
/// le branchement à l'API, puis les efface. Sans effet s'il n'y a rien.
/// Plusieurs appels en même temps partagent le même travail.
Future<void> migrateLocalFavorites(FavoriteRepository repo) =>
    _running ??= _migrate(repo).whenComplete(() => _running = null);

Future<void> _migrate(FavoriteRepository repo) async {
  final SharedPreferences prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (_) {
    return;
  }
  var retry = false;

  Future<void> attempt(Future<void> Function() call) async {
    try {
      await call();
    } on DioException catch (e) {
      if (!_gone.contains(e.response?.statusCode)) retry = true;
    } catch (_) {
      // Donnée locale illisible : on l'abandonne.
    }
  }

  final keys = prefs.getStringList(_favoritesKey) ?? const <String>[];
  for (final k in keys) {
    await attempt(() => repo.setFavorite(FavoriteRef.fromKey(k), true));
  }
  if (keys.isNotEmpty && !retry) await prefs.remove(_favoritesKey);

  // Si la panne est survenue, on s'arrête : on réessaiera au prochain lancement.
  final raw = prefs.getString(_collectionsKey);
  if (raw == null || retry) return;
  List<dynamic> remaining;
  try {
    remaining = [...jsonDecode(raw) as List];
  } catch (_) {
    await prefs.remove(_collectionsKey);
    return;
  }
  for (final e in [...remaining]) {
    final m = e as Map<String, dynamic>;
    String? id;
    await attempt(() async {
      id = (await repo.createCollection(m['name'] as String)).id;
    });
    if (id == null) {
      if (retry) break;
      remaining.remove(e);
      continue;
    }
    for (final k in (m['keys'] as List? ?? const [])) {
      await attempt(
        () => repo.setInCollection(id!, FavoriteRef.fromKey(k as String), true),
      );
    }
    remaining.remove(e);
    // On note ce qui reste, pour ne jamais recréer une collection déjà envoyée.
    await prefs.setString(_collectionsKey, jsonEncode(remaining));
  }
  if (remaining.isEmpty) await prefs.remove(_collectionsKey);
}
