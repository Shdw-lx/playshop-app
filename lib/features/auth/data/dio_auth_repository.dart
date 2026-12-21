import 'package:dio/dio.dart';
import 'package:playshop_app/core/network/api_endpoints.dart';
import 'package:playshop_app/features/auth/domain/auth_repository.dart';
import 'package:playshop_app/features/profile/data/profile_providers.dart';

/// Implémentation RÉELLE : appelle le backend Spring (/v1/auth/*).
class DioAuthRepository implements AuthRepository {
  DioAuthRepository(this._dio, this._profile);
  final Dio _dio;
  final ProfileLocalStore _profile;

  static const _networkErrors = {
    DioExceptionType.connectionTimeout,
    DioExceptionType.sendTimeout,
    DioExceptionType.receiveTimeout,
    DioExceptionType.connectionError,
  };

  @override
  Future<AuthTokens> signIn({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    final data = await _post(ApiEndpoints.login, {
      'email': email,
      'password': password,
      'rememberMe': rememberMe,
    }, registering: false);
    // Le profil lui-même sera branché sur /profiles/me à l'étape suivante.
    await _profile.ensureOnSignIn(_fullName(data));
    return _tokens(data);
  }

  @override
  Future<AuthTokens> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final data = await _post(ApiEndpoints.register, {
      'fullName': fullName,
      'email': email,
      'password': password,
      // Le formulaire interdit l'envoi sans avoir accepté les conditions.
      'acceptTerms': true,
    }, registering: true);
    await _profile.saveOnSignUp(fullName);
    return _tokens(data);
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {
    // Le backend n'a pas encore cette route : l'erreur sera donc affichée
    // tant que ton ami ne l'a pas ajoutée.
    await _post(ApiEndpoints.forgotPassword, {
      'email': email,
    }, registering: false);
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, Object?> body, {
    required bool registering,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(path, data: body);
      return res.data ?? const {};
    } on DioException catch (e) {
      throw _toAuthException(e, registering: registering);
    }
  }

  /// Jamais de corps de requête ni de mot de passe dans les erreurs.
  AuthException _toAuthException(DioException e, {required bool registering}) {
    if (_networkErrors.contains(e.type)) {
      return const AuthException(AuthErrorCode.network);
    }
    final status = e.response?.statusCode;
    if (registering && status == 409) {
      return const AuthException(AuthErrorCode.emailTaken);
    }
    if (!registering && (status == 401 || status == 403)) {
      return const AuthException(AuthErrorCode.invalidCredentials);
    }
    return const AuthException(AuthErrorCode.unknown);
  }

  AuthTokens _tokens(Map<String, dynamic> data) {
    final access = data['accessToken'];
    if (access is! String || access.isEmpty) {
      throw const AuthException(AuthErrorCode.unknown);
    }
    final refresh = data['refreshToken'];
    return AuthTokens(
      accessToken: access,
      refreshToken: refresh is String ? refresh : null,
    );
  }

  String _fullName(Map<String, dynamic> data) {
    final user = data['user'];
    final name = user is Map ? user['fullName'] : null;
    return name is String ? name : '';
  }
}
