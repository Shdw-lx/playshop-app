import 'dart:typed_data';

import 'package:dio/dio.dart' show CancelToken;
import 'package:playshop_app/core/network/upload_progress.dart';
import 'package:playshop_app/shared/utils/format_price.dart';

/// Les trois familles de la maquette 10 : Produits / Services / Gastronomie.
enum OfferKind { product, service, gastronomy }

enum OfferStatus { available, temporarilyUnavailable, outOfStock, archived }

enum OfferCurrency {
  xaf('XAF'),
  eur('EUR'),
  cad('CAD');

  const OfferCurrency(this.code);
  final String code;
}

class Offer {
  const Offer({
    required this.id,
    required this.shopId,
    required this.shopName,
    required this.kind,
    required this.name,
    required this.price,
    required this.currency,
    required this.createdAt,
    this.shopCity,
    this.category,
    this.description,
    this.sizes = const [],
    this.trackStock = false,
    this.stockQuantity,
    this.status = OfferStatus.available,
    this.purchasable = true,
    this.photoUrls = const [],
  });

  final String id;
  final String shopId;
  final String shopName;

  /// Le serveur ne l'envoie pas encore dans une offre.
  final String? shopCity;
  final OfferKind kind;
  final String name;

  /// Texte libre (ex. « Mode › Robes »).
  final String? category;
  final String? description;
  final int price;
  final OfferCurrency currency;
  final List<String> sizes;
  final bool trackStock;
  final int? stockQuantity;
  final OfferStatus status;
  final bool purchasable;
  final List<String> photoUrls;
  final DateTime createdAt;

  /// « 18 500 FCFA » ; `quantity` multiplie le prix (total du bouton).
  String priceLabel(String locale, {int quantity = 1}) => formatPrice(
    price * quantity,
    currencyCode: currency.code,
    locale: locale,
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
    required this.shopId,
    required this.kind,
    required this.name,
    required this.price,
    required this.category,
    this.sizes = const [],
    this.trackStock = false,
    this.stockQuantity,
    this.photos = const [],
  });

  final String shopId;
  final OfferKind kind;
  final String name;
  final int price;
  final String category;
  final List<String> sizes;
  final bool trackStock;
  final int? stockQuantity;

  /// Photos à envoyer (3 maximum) : le serveur ne garde que leurs adresses.
  final List<Uint8List> photos;
}

/// Contrat des offres. Le serveur reste seul juge des droits.
abstract class OfferRepository {
  Future<List<Offer>> search(OfferQuery query);
  Future<Offer?> byId(String id);
  Future<List<Offer>> byShop(String shopId);
  Future<Offer> create(
    OfferDraft draft, {
    UploadProgress? onProgress,
    CancelToken? cancelToken,
  });

  /// « Supprimer » archive l'offre côté serveur.
  Future<void> delete(String id);

  /// Toutes les offres de l'utilisateur (de toutes ses boutiques).
  Future<List<Offer>> mine();
  Future<Offer> setStatus(String id, OfferStatus status);
}
