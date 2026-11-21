import 'package:intl/intl.dart';

/// 18500 → « 18 500 FCFA » (séparateur selon la langue).
String formatFcfa(int amount, {required String locale}) =>
    '${NumberFormat.decimalPattern(locale).format(amount)} FCFA';

/// Prix dans la devise de l'offre : 'XAF', 'EUR' ou 'CAD'.
String formatPrice(
  int amount, {
  required String currencyCode,
  required String locale,
}) => switch (currencyCode) {
  'EUR' => NumberFormat.currency(
    locale: locale,
    symbol: '€',
    decimalDigits: 0,
  ).format(amount),
  'CAD' => NumberFormat.currency(
    locale: locale,
    symbol: r'CA$',
    decimalDigits: 0,
  ).format(amount),
  _ => formatFcfa(amount, locale: locale),
};
