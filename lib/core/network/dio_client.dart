import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/config/app_config.dart';
import 'package:playshop_app/core/network/auth_interceptor.dart';
import 'package:playshop_app/core/network/idempotency_interceptor.dart';
import 'package:playshop_app/core/security/session_controller.dart';
import 'package:playshop_app/core/security/token_storage.dart';

final dioProvider = Provider<Dio>((ref) {
  final config = ref.watch(appConfigProvider);

  final dio = Dio(
    BaseOptions(
      baseUrl: config.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      headers: const {'Accept': 'application/json'},
    ),
  );

  dio.interceptors.addAll([
    AuthInterceptor(
      tokens: ref.watch(tokenStorageProvider),
      onUnauthorized: () => ref.read(sessionControllerProvider.notifier).expire(),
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
