import 'package:dio/dio.dart';
import 'package:playshop_app/core/errors/failure.dart';

/// DioException -> Failure. Le contrat d'erreur du backend n'est pas encore
/// défini : on lit `code` et `errors` de façon défensive.
Failure mapDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return const TimeoutFailure();
    case DioExceptionType.connectionError:
      return const NetworkFailure();
    case DioExceptionType.cancel:
      return const CancelledFailure();
    case DioExceptionType.badResponse:
      return _fromResponse(e.response);
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      return e.error is Failure ? e.error as Failure : const UnknownFailure();
  }
}

Failure _fromResponse(Response<dynamic>? r) {
  final status = r?.statusCode;
  final body = r?.data;
  final code = body is Map ? body['code']?.toString() : null;

  switch (status) {
    case 400:
    case 422:
      return ValidationFailure(
        fieldErrors: _fieldErrors(body),
        code: code,
        statusCode: status,
      );
    case 401:
      return UnauthorizedFailure(code: code);
    case 403:
      return ForbiddenFailure(code: code);
    case 404:
      return NotFoundFailure(code: code);
    case 409:
      return ConflictFailure(code: code);
    case 429:
      return RateLimitedFailure(code: code);
    default:
      if (status != null && status >= 500) {
        return ServerFailure(code: code, statusCode: status);
      }
      return const UnknownFailure();
  }
}

Map<String, List<String>> _fieldErrors(Object? body) {
  if (body is! Map || body['errors'] is! Map) return const {};
  final raw = body['errors'] as Map;
  return {
    for (final entry in raw.entries)
      entry.key.toString(): entry.value is List
          ? [for (final v in entry.value as List) v.toString()]
          : [entry.value.toString()],
  };
}
