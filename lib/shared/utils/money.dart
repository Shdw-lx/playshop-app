import 'package:intl/intl.dart';

/// Montant en UNITÉS MINEURES ENTIÈRES (jamais de float : cahier §2.3).
/// FCFA : 0 décimale (10 000 FCFA = 10000). CAD : 2 décimales (12,50 $ = 1250).
class Money {
  const Money(this.minorUnits, this.currency);
  final int minorUnits;
  final String currency;
}

// Devises connues. Une devise absente lève une erreur : ne jamais deviner
// un format (barèmes par pays/devise encore à arbitrer).
const _decimals = {'XAF': 0, 'XOF': 0, 'CAD': 2, 'EUR': 2, 'USD': 2};
const _symbols = {
  'XAF': 'FCFA',
  'XOF': 'FCFA',
  'CAD': 'CAD',
  'EUR': '€',
  'USD': 'USD',
};

String formatMoney(Money money, {required String locale}) {
  final digits = _decimals[money.currency];
  if (digits == null) {
    throw UnsupportedError('Devise non supportée : ${money.currency}');
  }
  final negative = money.minorUnits < 0;
  final abs = money.minorUnits.abs();
  final factor = digits == 0 ? 1 : 100;

  final whole = NumberFormat.decimalPattern(locale).format(abs ~/ factor);
  var number = whole;
  if (digits > 0) {
    final decSep = NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP;
    number = '$whole$decSep${(abs % factor).toString().padLeft(digits, '0')}';
  }
  // Espace insécable entre montant et symbole.
  return '${negative ? '-' : ''}$number ${_symbols[money.currency]}';
}
