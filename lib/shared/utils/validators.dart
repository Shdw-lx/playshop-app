import 'package:playshop_app/app/l10n/generated/app_localizations.dart';

/// Les validateurs renvoient un CODE (pas un texte) : l'UI le traduit.
enum FieldError { required, invalidEmail, invalidPhone }

abstract final class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  // E.164 permissif : + optionnel, 8 à 15 chiffres. Le serveur reste juge.
  static final _phone = RegExp(r'^\+?[0-9]{8,15}$');

  static FieldError? required(String? v) =>
      (v == null || v.trim().isEmpty) ? FieldError.required : null;

  static FieldError? email(String? v) {
    final r = required(v);
    if (r != null) return r;
    return _email.hasMatch(v!.trim()) ? null : FieldError.invalidEmail;
  }

  static FieldError? phone(String? v) {
    final r = required(v);
    if (r != null) return r;
    final cleaned = v!.replaceAll(RegExp(r'[\s.-]'), '');
    return _phone.hasMatch(cleaned) ? null : FieldError.invalidPhone;
  }
}

extension FieldErrorMessage on FieldError {
  String message(AppLocalizations l10n) => switch (this) {
        FieldError.required => l10n.fieldRequired,
        FieldError.invalidEmail => l10n.fieldInvalidEmail,
        FieldError.invalidPhone => l10n.fieldInvalidPhone,
      };
}
