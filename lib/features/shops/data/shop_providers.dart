import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/config/app_config.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/core/storage/display_cache.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';

/// Boutiques créées par l'utilisateur, gardées sur l'appareil EN ATTENDANT
/// l'API (contenu public de la boutique seulement).
class ShopLocalStore {
  ShopLocalStore(this._cache);
  final DisplayCache _cache;

  static const _key = 'shops.mine';

  List<Map<String, dynamic>> read() {
    final raw = _cache.read(_key);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  Future<void> write(List<Map<String, dynamic>> value) =>
      _cache.write(_key, jsonEncode(value));

  Future<void> clear() => _cache.remove(_key);
}

String? _opt(String? s) {
  final t = (s ?? '').trim();
  return t.isEmpty ? null : t;
}

Shop? _parse(Map<String, dynamic> m) {
  try {
    final category = m['category'] as String?;
    return Shop(
      id: m['id'] as String,
      name: m['name'] as String,
      kind: ShopKind.values.byName(m['kind'] as String),
      createdAt: DateTime.parse(m['createdAt'] as String),
      category: category == null ? null : ShopCategory.values.byName(category),
      description: _opt(m['description'] as String?),
      city: _opt(m['city'] as String?),
      area: _opt(m['area'] as String?),
      country: _opt(m['country'] as String?),
      isMine: true,
    );
  } catch (_) {
    return null; // entrée abîmée : on l'ignore
  }
}

/// Implémentation locale (sans serveur) : AUCUNE donnée inventée. Les
/// compteurs d'une boutique neuve sont réellement à zéro.
class LocalShopRepository implements ShopRepository {
  LocalShopRepository(this._store);
  final ShopLocalStore _store;

  @override
  Future<List<Shop>> myShops() async =>
      _store.read().map(_parse).whereType<Shop>().toList();

  @override
  Future<Shop?> byId(String id) async {
    for (final shop in await myShops()) {
      if (shop.id == id) return shop;
    }
    return null;
  }

  @override
  Future<Shop> create(ShopDraft d) async {
    final map = <String, dynamic>{
      'id': DateTime.now().microsecondsSinceEpoch.toRadixString(36),
      'name': d.name.trim(),
      'kind': d.kind.name,
      'createdAt': DateTime.now().toIso8601String(),
      'category': d.category?.name,
      'description': _opt(d.description),
      'city': _opt(d.city),
      'area': _opt(d.area),
      'country': _opt(d.country),
    };
    final list = _store.read()..add(map);
    await _store.write(list);
    return _parse(map)!;
  }
}

final shopLocalStoreProvider = Provider<ShopLocalStore>(
  (ref) => ShopLocalStore(ref.watch(displayCacheProvider)),
);

final shopRepositoryProvider = Provider<ShopRepository>((ref) {
  // L'implémentation locale ne doit JAMAIS partir en production.
  if (ref.read(appConfigProvider).isProd) {
    throw UnimplementedError('ShopRepository réel à brancher avant la prod.');
  }
  return LocalShopRepository(ref.watch(shopLocalStoreProvider));
});

// Dépend de la session : déconnexion => les données sont jetées.
final myShopsProvider = FutureProvider.autoDispose<List<Shop>>((ref) {
  ref.watch(sessionControllerProvider);
  return ref.watch(shopRepositoryProvider).myShops();
});

final shopProvider = FutureProvider.autoDispose.family<Shop?, String>(
  (ref, id) => ref.watch(shopRepositoryProvider).byId(id),
);
