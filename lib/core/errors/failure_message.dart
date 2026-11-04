import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/core/errors/failure.dart';

/// Failure -> message localisé (FR/EN). `switch` exhaustif : ajouter un
/// type de Failure force à ajouter son message.
extension FailureMessage on Failure {
  String message(AppLocalizations l10n) => switch (this) {
        NetworkFailure() => l10n.errorNetwork,
        TimeoutFailure() => l10n.errorTimeout,
        CancelledFailure() => l10n.errorUnknown,
        UnauthorizedFailure() => l10n.errorUnauthorized,
        ForbiddenFailure() => l10n.errorForbidden,
        NotFoundFailure() => l10n.errorNotFound,
        ConflictFailure() => l10n.errorConflict,
        ValidationFailure() => l10n.errorValidation,
        RateLimitedFailure() => l10n.errorRateLimited,
        ServerFailure() => l10n.errorServer,
        UnknownFailure() => l10n.errorUnknown,
      };
}
