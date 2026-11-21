import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/core/network/api_error.dart';

/// Message affiché quand une action sur une offre échoue (d'après le `code`
/// du serveur, jamais son texte).
String offerErrorMessage(Object error, AppLocalizations l10n) {
  if (isNetworkError(error)) return l10n.errorNetwork;
  return switch (apiErrorCode(error)) {
    'PHOTO_REQUIRED' => l10n.newOfferPhotoRequired,
    'KIND_NOT_ALLOWED_FOR_SHOP_TYPE' => l10n.offerErrorKind,
    'STOCK_REQUIRED' => l10n.offerStockInvalid,
    'DERIVED_STATUS' => l10n.offerErrorDerivedStatus,
    'IMAGE_TOO_LARGE' || 'FILE_TOO_LARGE' => l10n.errorImageTooLarge,
    'INVALID_IMAGE' ||
    'UNSUPPORTED_IMAGE' ||
    'EMPTY_FILE' => l10n.errorImageInvalid,
    'NOT_SHOP_OWNER' || 'FORBIDDEN' => l10n.errorForbidden,
    'PRODUCT_NOT_FOUND' || 'PRODUCT_ARCHIVED' => l10n.offerNotFound,
    _ => l10n.newOfferError,
  };
}
