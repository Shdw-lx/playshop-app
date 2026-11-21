import 'package:dio/dio.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';

/// Message à afficher quand une action sur une boutique échoue. On se base
/// sur le `code` du serveur, jamais sur son texte (anglais, non traduit).
String shopErrorMessage(Object error, AppLocalizations l10n) {
  if (error is DioException) {
    const network = {
      DioExceptionType.connectionTimeout,
      DioExceptionType.sendTimeout,
      DioExceptionType.receiveTimeout,
      DioExceptionType.connectionError,
    };
    if (network.contains(error.type)) return l10n.errorNetwork;

    final data = error.response?.data;
    final code = data is Map ? data['code']?.toString() : null;
    switch (code) {
      case 'SHOP_LIMIT_REACHED':
        return l10n.shopErrorLimit;
      case 'CATEGORY_INVALID':
        return l10n.shopCategoryRequired;
      case 'SHOP_NOT_EDITABLE':
        return l10n.shopErrorNotEditable;
      case 'NOT_SHOP_OWNER':
      case 'FORBIDDEN':
        return l10n.errorForbidden;
      case 'IMAGE_TOO_LARGE':
      case 'FILE_TOO_LARGE':
        return l10n.errorImageTooLarge;
      case 'INVALID_IMAGE':
      case 'UNSUPPORTED_IMAGE':
      case 'EMPTY_FILE':
        return l10n.errorImageInvalid;
    }
  }
  return l10n.authErrorGeneric;
}
