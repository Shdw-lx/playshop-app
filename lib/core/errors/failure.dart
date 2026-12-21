/// Erreurs métier/techniques typées, indépendantes de Dio.
/// L'UI ne montre jamais un message serveur brut : voir failure_message.dart.
sealed class Failure {
  const Failure({this.code, this.statusCode});

  /// Code applicatif renvoyé par l'API (ex. "stock_unavailable"), si présent.
  final String? code;
  final int? statusCode;
}

final class NetworkFailure extends Failure {
  const NetworkFailure();
}

final class TimeoutFailure extends Failure {
  const TimeoutFailure();
}

final class CancelledFailure extends Failure {
  const CancelledFailure();
}

final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({super.code}) : super(statusCode: 401);
}

final class ForbiddenFailure extends Failure {
  const ForbiddenFailure({super.code}) : super(statusCode: 403);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure({super.code}) : super(statusCode: 404);
}

/// 409 : conflit (ex. dernière unité déjà réservée, créneau complet).
final class ConflictFailure extends Failure {
  const ConflictFailure({super.code}) : super(statusCode: 409);
}

/// 400/422 : champs invalides ; [fieldErrors] = champ -> codes d'erreur.
final class ValidationFailure extends Failure {
  const ValidationFailure({
    this.fieldErrors = const {},
    super.code,
    super.statusCode,
  });
  final Map<String, List<String>> fieldErrors;
}

final class RateLimitedFailure extends Failure {
  const RateLimitedFailure({super.code}) : super(statusCode: 429);
}

final class ServerFailure extends Failure {
  const ServerFailure({super.code, super.statusCode});
}

final class UnknownFailure extends Failure {
  const UnknownFailure();
}
