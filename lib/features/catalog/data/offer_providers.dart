import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/network/dio_client.dart';
import 'package:playshop_app/features/catalog/data/dio_offer_repository.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/media/data/media_repository.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';

final offerRepositoryProvider = Provider<OfferRepository>(
  (ref) => DioOfferRepository(
    ref.watch(dioProvider),
    ref.watch(mediaRepositoryProvider),
    ref.watch(shopRepositoryProvider),
  ),
);

/// Offres correspondant à une recherche. `ref.invalidate(offersProvider)`
/// les recharge toutes (après une création, par exemple).
final offersProvider = FutureProvider.autoDispose
    .family<List<Offer>, OfferQuery>(
      (ref, query) => ref.watch(offerRepositoryProvider).search(query),
    );

/// Une offre par identifiant (pour la fiche produit).
final offerProvider = FutureProvider.autoDispose.family<Offer?, String>(
  (ref, id) => ref.watch(offerRepositoryProvider).byId(id),
);

/// Les offres d'une boutique (vitrine, « Autres articles »).
final shopOffersProvider = FutureProvider.autoDispose
    .family<List<Offer>, String>(
      (ref, shopId) => ref.watch(offerRepositoryProvider).byShop(shopId),
    );

/// Toutes mes offres (archivées comprises), pour l'écran Catalogue.
final myOffersProvider = FutureProvider.autoDispose<List<Offer>>(
  (ref) => ref.watch(offerRepositoryProvider).mine(),
);

/// Supprime (archive) une offre puis recharge les listes. C'est une fonction
/// fournie par un provider : elle continue de s'exécuter même si l'écran qui
/// l'a lancée disparaît (la page du fil se retire une fois l'offre supprimée).
final deleteOfferProvider = Provider<Future<void> Function(String id)>((ref) {
  return (id) async {
    await ref.read(offerRepositoryProvider).delete(id);
    ref
      ..invalidate(offersProvider)
      ..invalidate(offerProvider)
      ..invalidate(shopOffersProvider)
      ..invalidate(myOffersProvider);
  };
});

/// Vrai si cette boutique est l'une des miennes (pour afficher « Supprimer »
/// et cacher « Suivre »). Le serveur revérifiera toujours les droits.
final isMyShopProvider = Provider.autoDispose.family<bool, String>((
  ref,
  shopId,
) {
  final shops = ref.watch(myShopsProvider).value;
  return shops?.any((s) => s.id == shopId) ?? false;
});

/// Autres articles de la même boutique : même catégorie d'abord, puis les
/// plus récents. Maximum 10.
final relatedOffersProvider = FutureProvider.autoDispose
    .family<List<Offer>, String>((ref, id) async {
      final current = await ref.watch(offerProvider(id).future);
      if (current == null) return const [];
      final all = await ref.watch(shopOffersProvider(current.shopId).future);
      final others =
          [
            for (final o in all)
              if (o.id != id && o.status == OfferStatus.available) o,
          ]..sort((a, b) {
            final sameA = a.category == current.category ? 0 : 1;
            final sameB = b.category == current.category ? 0 : 1;
            if (sameA != sameB) return sameA.compareTo(sameB);
            return b.createdAt.compareTo(a.createdAt);
          });
      return others.take(10).toList();
    });
