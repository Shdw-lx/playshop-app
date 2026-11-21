import 'package:dio/dio.dart';

/// Code d'erreur du serveur (« SHOP_LIMIT_REACHED »…), ou null.
String? apiErrorCode(Object error) {
  if (error is! DioException) return null;
  final data = error.response?.data;
  return data is Map ? data['code']?.toString() : null;
}

/// Vrai si l'échec vient du réseau (hors ligne, délai dépassé).
bool isNetworkError(Object error) =>
    error is DioException &&
    const {
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.connectionError,
    }.contains(error.type);
