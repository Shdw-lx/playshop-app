import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/security/token_storage.dart';

/// `unknown` = restauration du jeton en cours au démarrage.
enum SessionStatus { unknown, signedOut, signedIn }

/// Source de vérité côté client de l'état de connexion.
/// Les droits (rôles, boutiques) restent contrôlés CÔTÉ SERVEUR :
/// ce contrôleur ne décide d'aucun droit, il pilote seulement la navigation.
class SessionController extends Notifier<SessionStatus> {
  @override
  SessionStatus build() {
    _restore();
    return SessionStatus.unknown;
  }

  TokenStorage get _tokens => ref.read(tokenStorageProvider);

  Future<void> _restore() async {
    final token = await _tokens.readAccessToken();
    state = token == null ? SessionStatus.signedOut : SessionStatus.signedIn;
  }

  Future<void> signIn({
    required String accessToken,
    String? refreshToken,
  }) async {
    await _tokens.save(accessToken: accessToken, refreshToken: refreshToken);
    state = SessionStatus.signedIn;
  }

  Future<void> signOut() async {
    await _tokens.clear();
    state = SessionStatus.signedOut;
  }

  /// Appelé sur 401 (session révoquée, jeton expiré).
  Future<void> expire() => signOut();
}

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionStatus>(SessionController.new);
