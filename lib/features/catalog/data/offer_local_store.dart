import 'dart:convert';
import 'dart:typed_data';

import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stockage local des offres de l'utilisateur (en attendant l'API).
class OfferLocalStore {
  static const _key = 'offers.mine';
  static const _maxOffers = 30;

  Future<List<Offer>> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return [
        for (final e in list) _fromJson(Map<String, dynamic>.from(e as Map)),
      ];
    } catch (_) {
      return const [];
    }
  }

  /// [offers] : de la plus récente à la plus ancienne.
  /// Renvoie false si le stockage de l'appareil est plein.
  Future<bool> write(List<Offer> offers) async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final json = jsonEncode([
        for (final o in offers.take(_maxOffers)) _toJson(o),
      ]);
      return await prefs.setString(_key, json);
    } catch (_) {
      return false;
    }
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  Map<String, dynamic> _toJson(Offer o) => {
    'id': o.id,
    'shopId': o.shopId,
    'shopName': o.shopName,
    'shopCity': o.shopCity,
    'kind': o.kind.name,
    'name': o.name,
    'category': o.category,
    'price': o.priceFcfa,
    'sizes': o.sizes,
    'trackStock': o.trackStock,
    'status': o.status.name,
    'photos': [for (final p in o.photos) base64Encode(p)],
    'createdAt': o.createdAt.toIso8601String(),
  };

  Offer _fromJson(Map<String, dynamic> j) => Offer(
    id: j['id'] as String,
    shopId: j['shopId'] as String,
    shopName: j['shopName'] as String? ?? '',
    shopCity: j['shopCity'] as String?,
    kind: OfferKind.values.byName(j['kind'] as String),
    name: j['name'] as String,
    category: j['category'] as String?,
    priceFcfa: j['price'] as int,
    sizes: [
      for (final s in j['sizes'] as List<dynamic>? ?? const []) s as String,
    ],
    trackStock: j['trackStock'] as bool? ?? false,
    status: OfferStatus.values.byName(j['status'] as String? ?? 'available'),
    photos: [
      for (final p in j['photos'] as List<dynamic>? ?? const [])
        Uint8List.fromList(base64Decode(p as String)),
    ],
    createdAt: DateTime.parse(j['createdAt'] as String),
  );
}
