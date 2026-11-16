import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/errors/failure.dart';
import 'package:playshop_app/core/network/api_endpoints.dart';
import 'package:playshop_app/core/network/auth_interceptor.dart';
import 'package:playshop_app/core/network/dio_client.dart';
import 'package:playshop_app/core/network/error_mapper.dart';
import 'package:playshop_app/features/auth/domain/auth_repository.dart';

class RemoteAuthRepository implements AuthRepository {
  RemoteAuthRepository(this._dio);
  final Dio _dio;

  // Public endpoints MUST skip the auth interceptor: otherwise a wrong
  // password (401) would trigger a refresh / forced logout, and a stale
  // Bearer could be rejected by the JWT filter before reaching the controller.
  Options _public() => Options(extra: {AuthInterceptor.skipAuth: true});

  @override
  Future<AuthTokens> signIn({
    required String email,
    required String password,
    bool rememberMe = false,
  }) => _authCall(ApiEndpoints.login, {
    'email': email.trim(),
    'password': password,
    'rememberMe': rememberMe,
  });

  @override
  Future<AuthTokens> signUp({
    required String fullName,
    required String email,
    required String password,
    required bool acceptTerms,
  }) => _authCall(ApiEndpoints.register, {
    'fullName': fullName.trim(),
    'email': email.trim(),
    'password': password,
    'acceptTerms': acceptTerms,
  });

  @override
  Future<void> requestPasswordReset({required String email}) async {
    try {
      await _dio.post<void>(
        ApiEndpoints.forgotPassword,
        data: {'email': email.trim()},
        options: _public(),
      );
    } on DioException catch (e) {
      throw _toAuthException(e);
    }
  }

  Future<AuthTokens> _authCall(String path, Map<String, dynamic> body) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        path,
        data: body,
        options: _public(),
      );
      final data = res.data ?? const <String, dynamic>{};
      final access = data['accessToken'] as String?;
      if (access == null) throw const AuthException(AuthErrorCode.unknown);
      return AuthTokens(
        accessToken: access,
        refreshToken: data['refreshToken'] as String?,
      );
    } on DioException catch (e) {
      throw _toAuthException(e);
    }
  }

  AuthException _toAuthException(DioException e) =>
      switch (mapDioException(e)) {
        UnauthorizedFailure() => const AuthException(AuthErrorCode.invalidCredentials),
        ConflictFailure() => const AuthException(AuthErrorCode.emailTaken),
        NetworkFailure() || TimeoutFailure() => const AuthException(AuthErrorCode.network),
        _ => const AuthException(AuthErrorCode.unknown),
      };
}

final authRepositoryProvider = Provider<AuthRepository>(
      (ref) => RemoteAuthRepository(ref.watch(dioProvider)),
);