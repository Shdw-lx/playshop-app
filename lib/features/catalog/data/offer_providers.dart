import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/config/app_config.dart';
import 'package:playshop_app/features/catalog/data/local_offer_repository.dart';
import 'package:playshop_app/features/catalog/data/offer_local_store.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';

// TODO: copie ici l'import de appConfigProvider (voir shop_providers.dart)

final offerLocalStoreProvider = Provider<OfferLocalStore>((ref) {
  return OfferLocalStore();
});

final offerRepositoryProvider = Provider<OfferRepository>((ref) {
  if (ref.watch(appConfigProvider).isProd) {
    throw UnimplementedError('OfferRepository : API pas encore branchée.');
  }
  return LocalOfferRepository(ref.watch(offerLocalStoreProvider), () async {
    final shops = await ref.read(myShopsProvider.future);
    return shops.isEmpty ? null : shops.first;
  });
});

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

/// Toutes mes offres (archivées comprises), pour l'écran Catalogue.
final myOffersProvider = FutureProvider.autoDispose<List<Offer>>(
  (ref) => ref.watch(offerRepositoryProvider).mine(),
);
