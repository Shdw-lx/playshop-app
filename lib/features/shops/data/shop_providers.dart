import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/network/dio_client.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/shops/data/dio_shop_repository.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';

final shopRepositoryProvider = Provider<ShopRepository>(
  (ref) => DioShopRepository(ref.watch(dioProvider)),
);

/// Catégories proposées à la création (liste du serveur).
final shopCategoriesProvider = FutureProvider.autoDispose<List<ShopCategory>>(
  (ref) => ref.watch(shopRepositoryProvider).categories(),
);

// Dépend de la session : déconnexion => les données sont jetées.
final myShopsProvider = FutureProvider.autoDispose<List<Shop>>((ref) {
  final session = ref.watch(sessionControllerProvider);
  if (session != SessionStatus.signedIn) return const <Shop>[];
  ref.watch(sessionControllerProvider);
  return ref.watch(shopRepositoryProvider).myShops();
});

/// Une boutique : si elle est à moi on garde ma version (`isMine`), sinon
/// on la lit sur le serveur.
final shopProvider = FutureProvider.autoDispose.family<Shop?, String>((
  ref,
  id,
) async {
  final mine = await ref.watch(myShopsProvider.future);
  for (final shop in mine) {
    if (shop.id == id) return shop;
  }
  return ref.watch(shopRepositoryProvider).byId(id);
});
