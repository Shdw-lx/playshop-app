import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/network/api_endpoints.dart';
import 'package:playshop_app/core/network/auth_interceptor.dart';
import 'package:playshop_app/core/network/dio_client.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/core/security/token_storage.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/favorites/data/favorite_providers.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/shops/data/shop_draft_store.dart';
import 'package:playshop_app/features/shops/data/shop_providers.dart';

/// Déconnexion complète : révoque la session sur le serveur, efface ce qui
/// est gardé sur l'appareil (profil, publications, offres, favoris) pour
/// qu'un autre compte sur le même navigateur ne voie jamais les données du
/// précédent.
///
/// Passe par un provider : il reste utilisable même si l'écran qui l'appelle
/// disparaît pendant la déconnexion (la redirection ferme la page).
final signOutProvider = Provider<Future<void> Function()>((ref) {
  return () async {
    await _revokeOnServer(ref);

    await Future.wait([
      ref.read(profileLocalStoreProvider).clear(),
      ref.read(favoritesProvider.notifier).clear(),
    ]);

    ref
      ..invalidate(myProfileProvider)
      ..invalidate(feedControllerProvider)
      ..invalidate(offersProvider)
      ..invalidate(myOffersProvider)
      ..invalidate(myShopsProvider)
      ..invalidate(shopProvider);

    // En dernier : ferme la session, et le routeur renvoie vers la connexion.
    await ref.read(sessionControllerProvider.notifier).signOut();
  };
});

/// Dit au serveur d'invalider le refresh token. Un échec (hors ligne, jeton
/// déjà expiré) ne doit jamais empêcher la déconnexion locale.
Future<void> _revokeOnServer(Ref ref) async {
  try {
    final refresh = await ref.read(tokenStorageProvider).readRefreshToken();
    if (refresh == null) return;
    await ref
        .read(dioProvider)
        .post<void>(
          ApiEndpoints.logout,
          data: {'refreshToken': refresh},
          options: Options(extra: {AuthInterceptor.skipAuth: true}),
        )
        .timeout(const Duration(seconds: 5));
    ref.read(shopDraftStoreProvider).clear();
  } catch (_) {
    // Volontairement ignoré.
  }
}
