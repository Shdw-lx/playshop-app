import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/config/app_config.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/features/auth/domain/auth_repository.dart';

/// Implémentation DE DÉVELOPPEMENT : simule le serveur (≈ 0,7 s).
///  - connexion refusée si l'e-mail est `fail@test.com`
///  - inscription refusée si l'e-mail est `taken@test.com`
/// À remplacer par l'implémentation Dio quand l'API sera disponible.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this._profile);
  final ProfileLocalStore _profile;

  static const _latency = Duration(milliseconds: 700);

  @override
  Future<AuthTokens> signIn({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    await Future<void>.delayed(_latency);
    if (email.toLowerCase() == 'fail@test.com') {
      throw const AuthException(AuthErrorCode.invalidCredentials);
    }
    await _profile.ensureOnSignIn();
    return const AuthTokens(
      accessToken: 'dev-access-token',
      refreshToken: 'dev-refresh-token',
    );
  }

  @override
  Future<AuthTokens> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(_latency);
    if (email.toLowerCase() == 'taken@test.com') {
      throw const AuthException(AuthErrorCode.emailTaken);
    }
    await _profile.saveOnSignUp(fullName);
    return const AuthTokens(
      accessToken: 'dev-access-token',
      refreshToken: 'dev-refresh-token',
    );
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {
    await Future<void>.delayed(_latency);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  // Le faux serveur ne doit JAMAIS partir en production.
  if (ref.read(appConfigProvider).isProd) {
    throw UnimplementedError('AuthRepository réel à brancher avant la prod.');
  }
  return FakeAuthRepository(ref.watch(profileLocalStoreProvider));
});
