import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/core/security/session_controller.dart';

/// Retourne la route de redirection, ou null si l'accès est autorisé.
String? authRedirect({required SessionStatus session, required Uri location}) {
  final path = location.path;
  final isProtected = AppRoutes.protectedPrefixes.any(path.startsWith);

  if (isProtected && session == SessionStatus.signedOut) {
    final from = Uri.encodeComponent(location.toString());
    return '${AppRoutes.signIn}?from=$from';
  }
  if ((path == AppRoutes.signIn || path == AppRoutes.signUp) &&
      session == SessionStatus.signedIn) {
    return safeFromPath(location.queryParameters['from']);
  }
  return null;
}

/// N'accepte que des chemins internes ; sinon l'accueil.
String safeFromPath(String? from) =>
    (from != null && from.startsWith('/') && !from.startsWith('//'))
    ? from
    : AppRoutes.feed;
