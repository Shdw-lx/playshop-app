import 'dart:typed_data';

enum ShopKind { products, services, mixed }

enum ShopStatus {
  draft,
  pendingVerification,
  active,
  restricted,
  suspended,
  closed,
}

/// Catégorie fournie par le serveur (`/shop-categories`).
class ShopCategory {
  const ShopCategory({
    required this.id,
    required this.name,
    required this.slug,
  });

  final String id;
  final String name;
  final String slug;
}

class Shop {
  const Shop({
    required this.id,
    required this.name,
    required this.kind,
    this.status = ShopStatus.draft,
    this.createdAt,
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
    this.missingFields = const [],
    this.isMine = false,
  });

  final String id;
  final String name;
  final ShopKind kind;
  final ShopStatus status;

  /// Le serveur ne l'envoie pas encore.
  final DateTime? createdAt;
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

  /// Ce qui manque avant l'envoi en vérification (rempli par le serveur
  /// pour un brouillon).
  final List<String> missingFields;

  /// Le cahier (3.4) cite la modification pour un brouillon. On la propose
  /// tant que la boutique n'est ni suspendue ni fermée ; le serveur a le
  /// dernier mot (SHOP_NOT_EDITABLE).
  bool get isEditable =>
      isMine && status != ShopStatus.suspended && status != ShopStatus.closed;
}

/// Ce que l'utilisateur saisit pour créer sa boutique.
class ShopDraft {
  const ShopDraft({
    required this.kind,
    required this.name,
    required this.city,
    required this.country,
    required this.category,
    this.description = '',
    this.area = '',
  });

  final ShopKind kind;
  final String name;
  final String city;
  final String country;
  final ShopCategory category;
  final String description;
  final String area;
}

/// Contrat de la feature « boutiques ». Le serveur reste seul juge des
/// droits (nombre de boutiques, vérification, unicité du nom).
abstract interface class ShopRepository {
  Future<List<Shop>> myShops();
  Future<Shop?> byId(String id);
  Future<Shop> create(ShopDraft draft);
  Future<List<ShopCategory>> categories();

  /// Le type d'une boutique ne se modifie pas : `draft.kind` est ignoré.
  Future<Shop> update(String id, ShopDraft draft);
  Future<Shop> uploadLogo(String id, Uint8List bytes);
  Future<Shop> deleteLogo(String id);
  Future<Shop> uploadCover(String id, Uint8List bytes);
  Future<Shop> deleteCover(String id);

  /// Envoie un brouillon en vérification (DRAFT → PENDING_VERIFICATION).
  Future<Shop> submit(String id);

  /// Supprime un brouillon (le serveur refuse pour une boutique déjà envoyée).
  Future<void> deleteDraft(String id);
}
