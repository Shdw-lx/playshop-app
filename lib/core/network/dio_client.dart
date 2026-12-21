import 'dart:ui' show PlatformDispatcher;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/config/app_config.dart';
import 'package:playshop_app/core/network/auth_interceptor.dart';
import 'package:playshop_app/core/network/idempotency_interceptor.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/core/security/token_storage.dart';

/// Langue envoyée au backend (FR/EN uniquement, défaut FR).
/// TODO: brancher sur le provider de langue choisi par l'utilisateur.
String _localeCode() {
  final code = PlatformDispatcher.instance.locale.languageCode;
  return code == 'en' ? 'en' : 'fr';
}

class _LocaleInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Accept-Language'] = _localeCode();
    handler.next(options);
  }
}

final dioProvider = Provider<Dio>((ref) {
  final config = ref.watch(appConfigProvider);
  final baseUrl = config.resolvedApiBaseUrl;

  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: const {'Accept': 'application/json'},
    ),
  );

  dio.interceptors.addAll([
    _LocaleInterceptor(),
    AuthInterceptor(
      tokens: ref.watch(tokenStorageProvider),
      baseUrl: baseUrl,
      onUnauthorized: () =>
          ref.read(sessionControllerProvider.notifier).expire(),
    ),
    IdempotencyInterceptor(),
    if (config.enableNetworkLogs)
      LogInterceptor(
        request: true,
        requestHeader: false,
        requestBody: false,
        responseHeader: false,
        responseBody: false,
      ),
  ]);

  return dio;
});
