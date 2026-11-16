import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/config/app_config.dart';
import 'package:playshop_app/features/auth/data/dio_auth_repository.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/features/auth/domain/auth_repository.dart';
import 'package:playshop_app/core/network/dio_client.dart';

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

/// --dart-define=USE_FAKE_API=true : travailler sans le backend.
const _useFakeApi = bool.fromEnvironment('USE_FAKE_API');

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final profile = ref.watch(profileLocalStoreProvider);
  if (_useFakeApi) {
    // Le faux serveur ne doit JAMAIS partir en production.
    if (ref.read(appConfigProvider).isProd) {
      throw UnimplementedError('USE_FAKE_API interdit en production.');
    }
    return FakeAuthRepository(profile);
  }
  return DioAuthRepository(ref.watch(dioProvider), profile);
});
