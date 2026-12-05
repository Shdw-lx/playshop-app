import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';

/// Envoi en vérification et suppression d'un brouillon de boutique.
class ShopLifecycle {
  ShopLifecycle(this._ref);

  final Ref _ref;

  /// Renvoie la boutique mise à jour (statut PENDING_VERIFICATION).
  Future<Shop> submit(String id) async {
    final shop = await _ref.read(shopRepositoryProvider).submit(id);
    _ref
      ..invalidate(myShopsProvider)
      ..invalidate(shopProvider(id));
    return shop;
  }

  Future<void> deleteDraft(String id) =>
      _ref.read(shopRepositoryProvider).deleteDraft(id);

  /// À appeler une fois la vitrine quittée (après une suppression).
  void refresh() => _ref.invalidate(myShopsProvider);
}

final shopLifecycleProvider = Provider<ShopLifecycle>(ShopLifecycle.new);
