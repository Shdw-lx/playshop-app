import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/core/network/api_error.dart';

/// Message affiché quand une publication échoue (d'après le `code`).
String postErrorMessage(Object error, AppLocalizations l10n) {
  if (isNetworkError(error)) return l10n.errorNetwork;
  return switch (apiErrorCode(error)) {
    'IMAGE_TOO_LARGE' || 'FILE_TOO_LARGE' => l10n.errorImageTooLarge,
    'INVALID_IMAGE' ||
    'UNSUPPORTED_IMAGE' ||
    'EMPTY_FILE' => l10n.errorImageInvalid,
    _ => l10n.createPostError,
  };
}
