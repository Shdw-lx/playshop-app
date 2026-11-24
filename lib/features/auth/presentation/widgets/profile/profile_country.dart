import 'package:flutter/widgets.dart';
import 'package:playshop_app/shared/utils/country_name.dart';

final _isoCode = RegExp(r'^[A-Z]{2}$');

/// Vrai si la valeur est un code pays ISO (« CM »), pas un texte libre.
bool isCountryCode(String? value) => value != null && _isoCode.hasMatch(value);

/// Nom du pays dans la langue de l'appareil. Un ancien texte libre
/// (« Cameroun ») est renvoyé tel quel.
String? profileCountryLabel(BuildContext context, String? value) {
  if (value == null) return null;
  return isCountryCode(value) ? countryName(context, value) : value;
}
