import 'package:dio/dio.dart';
import 'package:playshop_app/core/network/api_endpoints.dart';
import 'package:playshop_app/core/security/token_storage.dart';

/// Ajoute le jeton d'accès. Sur 401 : tente UN refresh (rotation du refresh
/// token côté serveur), rejoue la requête une fois, sinon signale l'expiration.
///
/// QueuedInterceptor : les 401 simultanés sont traités un par un, donc un seul
/// refresh à la fois (indispensable avec un refresh token à rotation).
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required this.tokens,
    required this.onUnauthorized,
    required String baseUrl,
  }) : _plain = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           connectTimeout: const Duration(seconds: 10),
           receiveTimeout: const Duration(seconds: 20),
           headers: const {'Accept': 'application/json'},
         ),
       );

  final TokenStorage tokens;
  final void Function() onUnauthorized;

  /// Client SANS intercepteurs : sert au refresh et au rejeu.
  /// (Rejouer via le client principal bloquerait la file du QueuedInterceptor.)
  final Dio _plain;

  /// Endpoints publics (login, register, google, refresh...) :
  /// `Options(extra: {AuthInterceptor.skipAuth: true})`
  static const skipAuth = 'skipAuth';
  static const _retried = 'authRetried';

  bool _isPublic(RequestOptions o) => o.extra[skipAuth] == true;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isPublic(options)) {
      final token = await tokens.readAccessToken();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final req = err.requestOptions;

    if (err.response?.statusCode != 401 ||
        _isPublic(req) ||
        req.extra[_retried] == true) {
      return handler.next(err);
    }

    // Un refresh concurrent a peut-être déjà renouvelé le jeton.
    final current = await tokens.readAccessToken();
    final sent = req.headers['Authorization'];
    final alreadyRefreshed = current != null && sent != 'Bearer $current';

    if (!alreadyRefreshed && !await _refresh()) {
      await tokens.clear();
      onUnauthorized();
      return handler.next(err);
    }

    try {
      req.extra[_retried] = true;
      req.headers['Authorization'] = 'Bearer ${await tokens.readAccessToken()}';
      handler.resolve(await _plain.fetch<dynamic>(req));
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Future<bool> _refresh() async {
    final refresh = await tokens.readRefreshToken();
    if (refresh == null) return false;
    try {
      final res = await _plain.post<Map<String, dynamic>>(
        ApiEndpoints.refresh,
        data: {'refreshToken': refresh},
      );
      final body = res.data ?? const <String, dynamic>{};
      // Accepte {accessToken,...} ou {data:{accessToken,...}} (ApiResponse).
      final data = body['data'] is Map<String, dynamic>
          ? body['data'] as Map<String, dynamic>
          : body;
      final access = data['accessToken'] as String?;
      final newRefresh = data['refreshToken'] as String?;
      if (access == null) return false;
      await tokens.save(accessToken: access, refreshToken: newRefresh);
      return true;
    } catch (_) {
      return false;
    }
  }
}
