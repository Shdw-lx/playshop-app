import 'dart:typed_data';

/// Les trois familles de la maquette 10 : Produits / Services / Gastronomie.
enum OfferKind { product, service, gastronomy }

enum OfferStatus { available, outOfStock, archived }

class Offer {
  const Offer({
    required this.id,
    required this.shopId,
    required this.shopName,
    required this.kind,
    required this.name,
    required this.priceFcfa,
    required this.createdAt,
    this.shopCity,
    this.category,
    this.sizes = const [],
    this.trackStock = false,
    this.status = OfferStatus.available,
    this.photos = const [],
  });

  final String id;
  final String shopId;
  final String shopName;
  final String? shopCity;
  final OfferKind kind;
  final String name;

  /// Texte libre pour l'instant (ex. « Mode › Robes »).
  final String? category;
  final int priceFcfa;
  final List<String> sizes;
  final bool trackStock;
  final OfferStatus status;
  final List<Uint8List> photos;
  final DateTime createdAt;

  Offer copyWith({OfferStatus? status}) => Offer(
    id: id,
    shopId: shopId,
    shopName: shopName,
    shopCity: shopCity,
    kind: kind,
    name: name,
    priceFcfa: priceFcfa,
    createdAt: createdAt,
    category: category,
    sizes: sizes,
    trackStock: trackStock,
    status: status ?? this.status,
    photos: photos,
  );
}

/// Recherche de l'écran Découvrir.
class OfferQuery {
  const OfferQuery({this.text = '', this.kind});

  final String text;
  final OfferKind? kind;

  bool get isActive => text.trim().isNotEmpty || kind != null;

  @override
  bool operator ==(Object other) =>
      other is OfferQuery && other.text == text && other.kind == kind;

  @override
  int get hashCode => Object.hash(text, kind);
}

/// Ce que l'utilisateur saisit dans « Nouveau produit ».
class OfferDraft {
  const OfferDraft({
    required this.kind,
    required this.name,
    required this.priceFcfa,
    this.category = '',
    this.sizes = const [],
    this.trackStock = false,
    this.photos = const [],
  });

  final OfferKind kind;
  final String name;
  final int priceFcfa;
  final String category;
  final List<String> sizes;
  final bool trackStock;
  final List<Uint8List> photos;
}

/// Contrat des offres. L'API réelle remplacera l'implémentation locale.
abstract class OfferRepository {
  Future<List<Offer>> search(OfferQuery query);
  Future<Offer?> byId(String id);
  Future<Offer> create(OfferDraft draft);
  Future<void> delete(String id);

  /// Toutes les offres de l'utilisateur, archivées comprises.
  Future<List<Offer>> mine();
  Future<Offer> setStatus(String id, OfferStatus status);
}
