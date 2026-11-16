/// Jetons renvoyés par le serveur après connexion / inscription.
class AuthTokens {
  const AuthTokens({required this.accessToken, this.refreshToken});
  final String accessToken;
  final String? refreshToken;
}

enum AuthErrorCode { invalidCredentials, emailTaken, network, unknown }

class AuthException implements Exception {
  const AuthException(this.code);
  final AuthErrorCode code;

  // Jamais de mot de passe ni d'e-mail dans le message (pas de secrets en logs).
  @override
  String toString() => 'AuthException(${code.name})';
}

/// Contrat de la feature « auth ». Le serveur reste seul juge des droits.
abstract interface class AuthRepository {
  Future<AuthTokens> signIn({
    required String email,
    required String password,
    bool rememberMe = false,
  });

  Future<AuthTokens> signUp({
    required String fullName,
    required String email,
    required String password, required bool acceptTerms,
  });

  /// Doit répondre pareil que le compte existe ou non (pas d'énumération).
  Future<void> requestPasswordReset({required String email});
}
