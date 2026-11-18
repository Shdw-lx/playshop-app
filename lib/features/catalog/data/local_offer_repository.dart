import 'package:playshop_app/features/catalog/data/offer_local_store.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';

/// Implémentation de développement : tout reste sur l'appareil.
class LocalOfferRepository implements OfferRepository {
  LocalOfferRepository(this._store, this._loadShop);

  final OfferLocalStore _store;

  /// Boutique à laquelle rattacher les nouvelles offres (null si aucune).
  final Future<Shop?> Function() _loadShop;

  @override
  Future<List<Offer>> search(OfferQuery query) async {
    final text = query.text.trim().toLowerCase();
    return [
      for (final o in await _store.read())
        if (o.status != OfferStatus.archived &&
            (query.kind == null || o.kind == query.kind) &&
            (text.isEmpty || _matches(o, text)))
          o,
    ];
  }

  @override
  Future<Offer?> byId(String id) async {
    for (final o in await _store.read()) {
      if (o.id == id) return o;
    }
    return null;
  }

  @override
  Future<Offer> create(OfferDraft d) async {
    final shop = await _loadShop();
    if (shop == null) throw StateError('Aucune boutique.');
    final now = DateTime.now();
    final category = d.category.trim();
    final offer = Offer(
      id: now.microsecondsSinceEpoch.toString(),
      shopId: shop.id,
      shopName: shop.name,
      shopCity: shop.city,
      kind: d.kind,
      name: d.name.trim(),
      category: category.isEmpty ? null : category,
      priceFcfa: d.priceFcfa,
      sizes: d.sizes,
      trackStock: d.trackStock,
      photos: d.photos,
      createdAt: now,
    );
    final saved = await _store.write([offer, ...await _store.read()]);
    if (!saved) throw StateError('Stockage plein.');
    return offer;
  }

  bool _matches(Offer o, String text) => [
    o.name,
    o.category,
    o.shopName,
    o.shopCity,
  ].whereType<String>().any((v) => v.toLowerCase().contains(text));

  @override
  Future<List<Offer>> mine() => _store.read();

  @override
  Future<Offer> setStatus(String id, OfferStatus status) async {
    final all = await _store.read();
    late Offer updated;
    final next = [
      for (final o in all)
        if (o.id == id) updated = o.copyWith(status: status) else o,
    ];
    if (!await _store.write(next)) throw StateError('Stockage plein.');
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    final next = [
      for (final o in await _store.read())
        if (o.id != id) o,
    ];
    if (!await _store.write(next)) throw StateError('Stockage plein.');
  }
}
