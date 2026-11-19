import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';
import 'package:playshop_app/features/favorites/data/favorite_providers.dart';

/// Déconnexion complète : efface ce qui est gardé sur l'appareil (profil,
/// publications, offres, boutiques) pour qu'un autre compte sur le même
/// navigateur ne voie jamais les données du précédent.
///
/// Passe par un provider : il reste utilisable même si l'écran qui l'appelle
/// disparaît pendant la déconnexion (la redirection ferme la page).
final signOutProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    await Future.wait([
      ref.read(profileLocalStoreProvider).clear(),
      ref.read(feedLocalStoreProvider).clear(),
      ref.read(offerLocalStoreProvider).clear(),
      ref.read(shopLocalStoreProvider).clear(),
      ref.read(favoritesProvider.notifier).clear(),
    ]);

    ref
      ..invalidate(myProfileProvider)
      ..invalidate(myPostsProvider)
      ..invalidate(feedControllerProvider)
      ..invalidate(offersProvider)
      ..invalidate(myOffersProvider)
      ..invalidate(myShopsProvider)
      ..invalidate(shopProvider);

    // En dernier : ferme la session, et le routeur renvoie vers la connexion.
    await ref.read(sessionControllerProvider.notifier).signOut();
  };
});
