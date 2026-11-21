import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/storage/display_cache.dart';

/// Brouillon de création de boutique, gardé sur l'appareil (appel entrant,
/// téléphone éteint…). Effacé à la création et à la déconnexion.
class ShopDraftStore {
  ShopDraftStore(this._cache);
  final DisplayCache _cache;

  static const _key = 'shops.draft';

  Map<String, dynamic>? read() {
    final raw = _cache.read(_key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> write(Map<String, dynamic> value) =>
      _cache.write(_key, jsonEncode(value));

  Future<void> clear() => _cache.remove(_key);
}

final shopDraftStoreProvider = Provider<ShopDraftStore>(
  (ref) => ShopDraftStore(ref.watch(displayCacheProvider)),
);
