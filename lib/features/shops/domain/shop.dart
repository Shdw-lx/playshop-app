enum ShopKind { products, services, mixed }

enum ShopCategory { fashion, tech, beauty, home, other }

class Shop {
  const Shop({
    required this.id,
    required this.name,
    required this.kind,
    required this.createdAt,
    this.category,
    this.description,
    this.city,
    this.area,
    this.country,
    this.logoUrl,
    this.bannerUrl,
    this.verified = false,
    this.followerCount = 0,
    this.offerCount = 0,
    this.rating,
    this.isMine = false,
  });

  final String id;
  final String name;
  final ShopKind kind;
  final DateTime createdAt;
  final ShopCategory? category;
  final String? description;
  final String? city;
  final String? area;
  final String? country;
  final String? logoUrl;
  final String? bannerUrl;
  final bool verified;
  final int followerCount;
  final int offerCount;
  final bool isMine;

  /// Note moyenne des avis vérifiés ; null tant qu'il n'y en a pas.
  final double? rating;
}

/// Ce que l'utilisateur saisit pour créer sa boutique.
class ShopDraft {
  const ShopDraft({
    required this.kind,
    required this.name,
    required this.city,
    this.category,
    this.description = '',
    this.area = '',
    this.country = '',
  });

  final ShopKind kind;
  final String name;
  final String city;
  final ShopCategory? category;
  final String description;
  final String area;
  final String country;
}

/// Contrat de la feature « boutiques ». Le serveur reste seul juge des
/// droits (nombre de boutiques, vérification, unicité du nom).
abstract interface class ShopRepository {
  Future<List<Shop>> myShops();
  Future<Shop?> byId(String id);
  Future<Shop> create(ShopDraft draft);
}
