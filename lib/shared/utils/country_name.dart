import 'package:country_picker/country_picker.dart';
import 'package:flutter/widgets.dart';

/// Nom du pays dans la langue de l'appareil à partir de son code ISO
/// (« CM » -> « Cameroun »). Un ancien texte libre est renvoyé tel quel.
String countryName(BuildContext context, String? value) {
  if (value == null || value.isEmpty) return '';
  final code = value.toUpperCase();
  if (code.length != 2) return value;
  return CountryLocalizations.of(context)?.countryName(countryCode: code) ??
      CountryService().findByCode(code)?.name ??
      value;
}
