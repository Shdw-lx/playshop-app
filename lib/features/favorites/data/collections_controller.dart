import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/features/favorites/domain/favorite_collection.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Collections de favoris, privées, sur l'appareil pour l'instant.
class CollectionsController extends Notifier<List<FavoriteCollection>> {
  static const _key = 'favorites.collections';

  @override
  List<FavoriteCollection> build() {
    _load();
    return const [];
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return;
      final saved = [
        for (final e in jsonDecode(raw) as List)
          FavoriteCollection.fromJson(e as Map<String, dynamic>),
      ];
      state = [
        ...saved,
        for (final c in state)
          if (!saved.any((s) => s.id == c.id)) c,
      ];
    } catch (_) {
      // Stockage indisponible : on part d'une liste vide.
    }
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode([for (final c in state) c.toJson()]),
      );
    } catch (_) {}
  }

  Future<String> create(String name) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    state = [...state, FavoriteCollection(id: id, name: name.trim())];
    await _save();
    return id;
  }

  Future<void> delete(String id) async {
    state = [
      for (final c in state)
        if (c.id != id) c,
    ];
    await _save();
  }

  /// Met ou retire un favori d'une collection.
  Future<void> toggleIn(String id, String key) async {
    state = [
      for (final c in state)
        if (c.id == id)
          c.copyWith(
            keys: c.keys.contains(key)
                ? [
                    for (final k in c.keys)
                      if (k != key) k,
                  ]
                : [...c.keys, key],
          )
        else
          c,
    ];
    await _save();
  }
}

final collectionsProvider =
    NotifierProvider<CollectionsController, List<FavoriteCollection>>(
      CollectionsController.new,
    );
