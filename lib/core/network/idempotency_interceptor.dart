import 'dart:math';

import 'package:dio/dio.dart';

/// Ajoute `Idempotency-Key` aux requêtes mutantes (POST/PUT/PATCH/DELETE).
///
/// Pour qu'un retry réutilise la même clé (indispensable pour paiements,
/// remboursements, récompenses : jamais de double traitement), générer la clé
/// une fois et la passer via `Options(extra: {IdempotencyInterceptor.extraKey: key})`.
class IdempotencyInterceptor extends Interceptor {
  static const header = 'Idempotency-Key';
  static const extraKey = 'idempotencyKey';
  static const _mutating = {'POST', 'PUT', 'PATCH', 'DELETE'};

  static final _rng = Random.secure();

  static String newKey() {
    final bytes = List<int>.generate(16, (_) => _rng.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (_mutating.contains(options.method.toUpperCase()) &&
        !options.headers.containsKey(header)) {
      options.headers[header] =
          (options.extra[extraKey] as String?) ?? newKey();
    }
    handler.next(options);
  }
}
