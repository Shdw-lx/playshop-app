import 'package:dio/dio.dart';
import 'package:playshop_app/core/security/token_storage.dart';

/// Ajoute le jeton d'accès et signale l'expiration de session sur 401.
/// Le refresh de jeton sera ajouté quand le contrat d'auth du backend sera fixé.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.tokens, required this.onUnauthorized});

  final TokenStorage tokens;
  final void Function() onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await tokens.readAccessToken();
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) onUnauthorized();
    handler.next(err);
  }
}
